import { plainToInstance } from "class-transformer";
import { validate, ValidationError } from "class-validator";
import { EcgPayloadDto } from "./dto/ecg-payload.dto";

export class EcgValidationError extends Error {
  constructor(
    public readonly code: string,
    message: string,
    public readonly details?: unknown,
  ) {
    super(message);
    this.name = "EcgValidationError";
  }
}

export interface NormalizedEcgBatch {
  deviceCode: string;
  messageId: string;
  sequence?: number;
  measuredAt: Date;
  sampleRate: number;
  samples: number[];
  leadOff: boolean;
  firmwareVersion?: string;
}

const MAX_PAST_MS = 24 * 60 * 60 * 1000;
const MAX_FUTURE_MS = 5 * 60 * 1000;

export async function parseEcgPayload(
  raw: Buffer | string | unknown,
  topicDeviceCode: string,
  now = new Date(),
): Promise<NormalizedEcgBatch> {
  let value: unknown = raw;
  if (Buffer.isBuffer(raw) || typeof raw === "string") {
    try {
      value = JSON.parse(raw.toString());
    } catch {
      throw new EcgValidationError(
        "INVALID_JSON",
        "ECG payload is not valid JSON.",
      );
    }
  }

  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new EcgValidationError(
      "INVALID_PAYLOAD",
      "ECG payload must be a JSON object.",
    );
  }

  const dto = plainToInstance(EcgPayloadDto, value);
  const errors = await validate(dto, {
    whitelist: true,
    forbidNonWhitelisted: true,
    validationError: { target: false, value: false },
  });

  if (errors.length > 0) {
    throw new EcgValidationError(
      "INVALID_PAYLOAD",
      "ECG payload validation failed.",
      flattenErrors(errors),
    );
  }

  if (dto.deviceCode !== topicDeviceCode) {
    throw new EcgValidationError(
      "DEVICE_MISMATCH",
      "The deviceCode in the payload does not match the MQTT topic.",
    );
  }

  const measuredAt = new Date(dto.timestamp);
  const durationMs = (dto.samples.length / dto.sampleRate) * 1000;
  if (
    measuredAt.getTime() < now.getTime() - MAX_PAST_MS ||
    measuredAt.getTime() + durationMs > now.getTime() + MAX_FUTURE_MS
  ) {
    throw new EcgValidationError(
      "TIMESTAMP_OUT_OF_RANGE",
      "The ECG timestamp is outside the accepted window.",
    );
  }

  return {
    deviceCode: dto.deviceCode,
    messageId: dto.messageId,
    ...(dto.sequence === undefined ? {} : { sequence: dto.sequence }),
    measuredAt,
    sampleRate: dto.sampleRate,
    samples: dto.samples,
    leadOff: dto.leadOff ?? false,
    ...(dto.firmwareVersion === undefined
      ? {}
      : { firmwareVersion: dto.firmwareVersion }),
  };
}

function flattenErrors(
  errors: ValidationError[],
  parent = "",
): Array<{ field: string; messages: string[] }> {
  const output: Array<{ field: string; messages: string[] }> = [];
  for (const error of errors) {
    const field = parent ? `${parent}.${error.property}` : error.property;
    if (error.constraints) {
      output.push({ field, messages: Object.values(error.constraints) });
    }
    if (error.children?.length) {
      output.push(...flattenErrors(error.children, field));
    }
  }
  return output;
}
