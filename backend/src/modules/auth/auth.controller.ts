import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  Req,
} from "@nestjs/common";
import { ApiOperation, ApiTags } from "@nestjs/swagger";
import { Throttle } from "@nestjs/throttler";
import { Request } from "express";
import { Public } from "../../common/decorators/public.decorator";
import { CurrentUser } from "../../common/decorators/current-user.decorator";
import { AuthenticatedUser } from "../../common/types/authenticated-user";
import { AuthService } from "./auth.service";
import { ForgotPasswordDto } from "./dto/forgot-password.dto";
import { GoogleLoginDto } from "./dto/google-login.dto";
import { LoginDto } from "./dto/login.dto";
import { LogoutDto } from "./dto/logout.dto";
import {
  PasskeyLoginVerifyDto,
  PasskeyRegisterVerifyDto,
} from "./dto/passkey.dto";
import { RefreshTokenDto } from "./dto/refresh-token.dto";
import { RegisterDto } from "./dto/register.dto";
import { ResendVerificationDto } from "./dto/resend-verification.dto";
import { ResetPasswordDto } from "./dto/reset-password.dto";
import { VerifyEmailDto } from "./dto/verify-email.dto";

@ApiTags("Auth")
@Controller("auth")
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Public()
  @Post("register")
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  @ApiOperation({ summary: "Register a new account and send an email OTP" })
  async register(@Body() dto: RegisterDto) {
    return { data: await this.authService.register(dto) };
  }

  @Public()
  @Post("login")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Log in with email and password" })
  async login(@Body() dto: LoginDto, @Req() request: Request) {
    return { data: await this.authService.login(dto, requestMeta(request)) };
  }

  @Public()
  @Post("google")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Log in with a Google ID token" })
  async google(@Body() dto: GoogleLoginDto, @Req() request: Request) {
    return {
      data: await this.authService.googleLogin(dto, requestMeta(request)),
    };
  }

  @Post("passkeys/register/options")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Create WebAuthn registration options" })
  async passkeyRegisterOptions(@CurrentUser() user: AuthenticatedUser) {
    return {
      data: await this.authService.startPasskeyRegistration(user.id),
    };
  }

  @Post("passkeys/register/verify")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Store a newly registered passkey" })
  async passkeyRegisterVerify(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: PasskeyRegisterVerifyDto,
  ) {
    return {
      data: await this.authService.finishPasskeyRegistration(user.id, dto),
    };
  }

  @Public()
  @Post("passkeys/login/options")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @ApiOperation({ summary: "Create WebAuthn authentication options" })
  async passkeyLoginOptions() {
    return { data: await this.authService.startPasskeyLogin() };
  }

  @Public()
  @Post("passkeys/login/verify")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @ApiOperation({ summary: "Log in with a passkey assertion" })
  async passkeyLoginVerify(
    @Body() dto: PasskeyLoginVerifyDto,
    @Req() request: Request,
  ) {
    return {
      data: await this.authService.passkeyLogin(dto, requestMeta(request)),
    };
  }

  @Public()
  @Post("refresh")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 30, ttl: 60_000 } })
  @ApiOperation({ summary: "Rotate a refresh token" })
  async refresh(@Body() dto: RefreshTokenDto, @Req() request: Request) {
    return {
      data: await this.authService.refresh(
        dto.refreshToken,
        requestMeta(request),
      ),
    };
  }

  @Public()
  @Post("verify-email")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Verify an email address with a 6-digit OTP" })
  async verifyEmail(@Body() dto: VerifyEmailDto, @Req() request: Request) {
    return {
      data: await this.authService.verifyEmail(dto, requestMeta(request)),
    };
  }

  @Public()
  @Post("resend-verification")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 3, ttl: 60_000 } })
  @ApiOperation({ summary: "Resend the email verification code" })
  async resendVerification(@Body() dto: ResendVerificationDto) {
    return { data: await this.authService.resendVerification(dto) };
  }

  @Post("logout")
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: "Revoke the supplied refresh token" })
  async logout(@Body() dto: LogoutDto): Promise<void> {
    await this.authService.logout(dto.refreshToken);
  }

  @Post("logout-all")
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: "Revoke all refresh tokens for the current user" })
  async logoutAll(@CurrentUser() user: AuthenticatedUser): Promise<void> {
    await this.authService.logoutAll(user.id);
  }

  @Public()
  @Post("forgot-password")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 3, ttl: 60_000 } })
  @ApiOperation({ summary: "Send a password reset code to an email address" })
  async forgotPassword(@Body() dto: ForgotPasswordDto) {
    return { data: await this.authService.requestPasswordReset(dto) };
  }

  @Public()
  @Post("reset-password")
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @ApiOperation({ summary: "Reset a password using an emailed code" })
  async resetPassword(@Body() dto: ResetPasswordDto) {
    return { data: await this.authService.resetPassword(dto) };
  }
}

function requestMeta(request: Request) {
  return {
    ip: request.ip,
    userAgent: request.get("user-agent")?.slice(0, 255),
  };
}
