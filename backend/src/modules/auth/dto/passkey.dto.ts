import { IsObject, IsOptional, IsString, MaxLength } from "class-validator";

export class PasskeyRegisterVerifyDto {
  @IsObject()
  response!: Record<string, unknown>;

  @IsOptional()
  @IsString()
  @MaxLength(64)
  name?: string;
}

export class PasskeyLoginVerifyDto {
  @IsObject()
  response!: Record<string, unknown>;
}
