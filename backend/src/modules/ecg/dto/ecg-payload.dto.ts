import { Type } from "class-transformer";
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsInt,
  IsISO8601,
  IsOptional,
  IsString,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
} from "class-validator";

/**
 * Raw 12-bit ADC samples produced by the AD8232 front end. A batch is
 * normally one second at 250 Hz (250 samples); larger batches are accepted
 * to allow firmware to flush a short offline buffer in one publish.
 */
export const ECG_MAX_SAMPLES = 5_000;
export const ECG_ADC_MIN = 0;
export const ECG_ADC_MAX = 4_095;

export class EcgPayloadDto {
  @IsString()
  @Matches(/^[A-Za-z0-9_-]{3,64}$/)
  deviceCode!: string;

  @IsString()
  @Length(8, 64)
  messageId!: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  sequence?: number;

  @IsISO8601()
  timestamp!: string;

  @Type(() => Number)
  @IsInt()
  @Min(50)
  @Max(1_000)
  sampleRate!: number;

  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(ECG_MAX_SAMPLES)
  @IsInt({ each: true })
  @Min(ECG_ADC_MIN, { each: true })
  @Max(ECG_ADC_MAX, { each: true })
  samples!: number[];

  @IsOptional()
  @IsBoolean()
  leadOff?: boolean;

  @IsOptional()
  @IsString()
  @MaxLength(32)
  firmwareVersion?: string;
}
