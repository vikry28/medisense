import { Injectable } from "@nestjs/common";
import { EcgBatch, Prisma } from "@prisma/client";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";
import { PrismaService } from "../../prisma/prisma.service";
import { DevicesService } from "../devices/devices.service";
import {
  EcgHistoryQueryDto,
  EcgLatestQueryDto,
  ECG_HISTORY_DEFAULT_BATCHES,
  ECG_HISTORY_DEFAULT_POINTS,
} from "./dto/ecg-query.dto";

export const ECG_UNIT = "adc" as const;

type EcgBatchWithDevice = EcgBatch & {
  device: { deviceCode: string };
};

export function toEcgBatchDto(batch: EcgBatch, deviceCode?: string) {
  return {
    id: batch.id,
    deviceId: batch.deviceId,
    ...(deviceCode ? { deviceCode } : {}),
    messageId: batch.messageId,
    sequence: batch.sequence === null ? null : Number(batch.sequence),
    sampleRate: batch.sampleRate,
    unit: ECG_UNIT,
    samples: batch.samples,
    leadOff: batch.leadOff,
    measuredAt: batch.measuredAt,
    receivedAt: batch.receivedAt,
  };
}

/**
 * Min-max downsampling keeps waveform peaks (R waves) intact while bounding
 * the response size. For every bucket the lowest and highest sample are
 * emitted in their original order.
 */
export function downsampleMinMax(
  samples: number[],
  maxPoints: number,
): number[] {
  if (samples.length <= maxPoints || maxPoints < 4) {
    return samples.slice(0, Math.max(maxPoints, 1));
  }

  const target = maxPoints - (maxPoints % 2);
  const bucketCount = target / 2;
  const bucketSize = samples.length / bucketCount;
  const output: number[] = new Array(target);

  for (let bucket = 0; bucket < bucketCount; bucket += 1) {
    const start = Math.floor(bucket * bucketSize);
    const end = Math.max(start + 1, Math.floor((bucket + 1) * bucketSize));

    let minIndex = start;
    let maxIndex = start;
    for (let index = start + 1; index < end; index += 1) {
      if (samples[index] < samples[minIndex]) {
        minIndex = index;
      }
      if (samples[index] > samples[maxIndex]) {
        maxIndex = index;
      }
    }

    const offset = bucket * 2;
    if (minIndex <= maxIndex) {
      output[offset] = samples[minIndex];
      output[offset + 1] = samples[maxIndex];
    } else {
      output[offset] = samples[maxIndex];
      output[offset + 1] = samples[minIndex];
    }
  }

  return output;
}

@Injectable()
export class EcgService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly devicesService: DevicesService,
  ) {}

  async latest(userId: string, query: EcgLatestQueryDto) {
    if (query.deviceId) {
      await this.devicesService.assertAccess(userId, query.deviceId);
    }

    const batch = await this.prisma.ecgBatch.findFirst({
      where: {
        userId,
        ...(query.deviceId ? { deviceId: query.deviceId } : {}),
      },
      include: { device: { select: { deviceCode: true } } },
      orderBy: [{ measuredAt: "desc" }, { id: "desc" }],
    });

    return batch ? toEcgBatchDto(batch, batch.device.deviceCode) : null;
  }

  async history(userId: string, query: EcgHistoryQueryDto) {
    if (query.deviceId) {
      await this.devicesService.assertAccess(userId, query.deviceId);
    }

    const from = new Date(query.from);
    const to = new Date(query.to);
    if (from > to) {
      throw AppException.badRequest(
        ERROR_CODES.VALIDATION_ERROR,
        "from must be earlier than to.",
      );
    }

    const limit = query.limit ?? ECG_HISTORY_DEFAULT_BATCHES;
    const maxPoints = query.maxPoints ?? ECG_HISTORY_DEFAULT_POINTS;
    const where: Prisma.EcgBatchWhereInput = {
      userId,
      measuredAt: { gte: from, lte: to },
      ...(query.deviceId ? { deviceId: query.deviceId } : {}),
    };

    // Fetch newest-first so a bounded `limit` always returns the tail of the
    // requested window, then restore chronological order.
    const batches: EcgBatchWithDevice[] = await this.prisma.ecgBatch.findMany({
      where,
      include: { device: { select: { deviceCode: true } } },
      orderBy: [{ measuredAt: "desc" }, { id: "desc" }],
      take: limit,
    });
    batches.reverse();

    if (batches.length === 0) {
      return {
        deviceId: query.deviceId ?? null,
        deviceCode: null,
        sampleRate: null,
        unit: ECG_UNIT,
        from,
        to,
        batchCount: 0,
        leadOff: false,
        downsampled: false,
        samples: [] as number[],
      };
    }

    const flattened = batches.flatMap((batch) => batch.samples);
    const samples = downsampleMinMax(flattened, maxPoints);
    const first = batches[0];
    const last = batches[batches.length - 1];

    return {
      deviceId: first.deviceId,
      deviceCode: first.device.deviceCode,
      sampleRate: first.sampleRate,
      unit: ECG_UNIT,
      from: first.measuredAt,
      to: last.measuredAt,
      batchCount: batches.length,
      leadOff: batches.some((batch) => batch.leadOff),
      downsampled: samples.length !== flattened.length,
      samples,
    };
  }
}
