import { Type } from "class-transformer";
import {
  IsDateString,
  IsInt,
  IsOptional,
  IsUUID,
  Max,
  Min,
} from "class-validator";

export const ECG_HISTORY_MAX_BATCHES = 120;
export const ECG_HISTORY_DEFAULT_BATCHES = 30;
export const ECG_HISTORY_MAX_POINTS = 5_000;
export const ECG_HISTORY_DEFAULT_POINTS = 2_000;

export class EcgLatestQueryDto {
  @IsOptional()
  @IsUUID()
  deviceId?: string;
}

export class EcgHistoryQueryDto {
  @IsOptional()
  @IsUUID()
  deviceId?: string;

  @IsDateString()
  from!: string;

  @IsDateString()
  to!: string;

  /** Maximum number of one-second batches to read, newest first. */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(ECG_HISTORY_MAX_BATCHES)
  limit?: number;

  /** Downsampling target for the flattened waveform. */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(2)
  @Max(ECG_HISTORY_MAX_POINTS)
  maxPoints?: number;
}
