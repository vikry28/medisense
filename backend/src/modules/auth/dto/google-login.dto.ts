import { IsString, MaxLength, MinLength } from "class-validator";

export class GoogleLoginDto {
  @IsString()
  @MinLength(16)
  @MaxLength(4096)
  idToken!: string;
}
