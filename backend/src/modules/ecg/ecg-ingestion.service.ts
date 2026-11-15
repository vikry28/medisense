import { Injectable, Logger } from "@nestjs/common";
import { EventEmitter2 } from "@nestjs/event-emitter";
import { DeviceStatus, EcgBatch, Prisma } from "@prisma/client";
import { EVENTS } from "../../common/events";
import { PrismaService } from "../../prisma/prisma.service";
import { DeviceStatusEvent, DevicesService } from "../devices/devices.service";
import { toEcgBatchDto } from "./ecg.service";
import { EcgValidationError, parseEcgPayload } from "./ecg.validator";

export class EcgRejectedError extends Error {
  constructor(
    public readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = "EcgRejectedError";
  }
}

export type EcgIngestionResult =
  | { status: "stored"; batch: EcgBatch }
  | { status: "duplicate"; messageId: string };

@Injectable()
export class EcgIngestionService {
  private readonly logger = new Logger(EcgIngestionService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly devicesService: DevicesService,
    private readonly events: EventEmitter2,
  ) {}

  async ingest(
    topicDeviceCode: string,
    rawPayload: Buffer | string,
  ): Promise<EcgIngestionResult> {
    const payload = await parseEcgPayload(rawPayload, topicDeviceCode);

    const device = await this.devicesService.findActiveByCode(topicDeviceCode);
    if (!device) {
      throw new EcgRejectedError(
        "DEVICE_NOT_FOUND",
        `Unknown device ${topicDeviceCode}.`,
      );
    }

    const assignment = device.assignments[0];
    if (!assignment) {
      throw new EcgRejectedError(
        "DEVICE_NOT_PAIRED",
        `Device ${topicDeviceCode} is not paired with any account.`,
      );
    }

    try {
      const result = await this.prisma.$transaction(async (tx) => {
        const batch = await tx.ecgBatch.create({
          data: {
            deviceId: device.id,
            userId: assignment.userId,
            messageId: payload.messageId,
            ...(payload.sequence === undefined
              ? {}
              : { sequence: BigInt(payload.sequence) }),
            sampleRate: payload.sampleRate,
            samples: payload.samples,
            leadOff: payload.leadOff,
            measuredAt: payload.measuredAt,
          },
        });

        // ECG is published continuously, so it doubles as a presence signal.
        const updatedDevice = await tx.device.update({
          where: { id: device.id },
          data: {
            status: DeviceStatus.ONLINE,
            lastSeenAt: new Date(),
            ...(payload.firmwareVersion
              ? { firmwareVersion: payload.firmwareVersion }
              : {}),
          },
        });

        return {
          batch,
          device: updatedDevice,
          statusChanged: device.status !== DeviceStatus.ONLINE,
        };
      });

      this.events.emit(EVENTS.ECG_CREATED, {
        userId: assignment.userId,
        deviceId: device.id,
        deviceCode: topicDeviceCode,
        batch: toEcgBatchDto(result.batch),
      });

      if (result.statusChanged) {
        this.events.emit(EVENTS.DEVICE_STATUS_CHANGED, {
          userId: assignment.userId,
          deviceId: result.device.id,
          deviceCode: result.device.deviceCode,
          status: result.device.status,
          lastSeenAt: result.device.lastSeenAt,
        } satisfies DeviceStatusEvent);
      }

      return { status: "stored", batch: result.batch };
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === "P2002"
      ) {
        this.logger.debug(
          `Duplicate ECG batch ignored for ${topicDeviceCode} (${payload.messageId})`,
        );
        return { status: "duplicate", messageId: payload.messageId };
      }
      throw error;
    }
  }
}

export { EcgValidationError };
