import { HttpStatus, Injectable, Logger } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { User } from "@prisma/client";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";
import { hashPassword } from "../../common/utils/password";
import { PrismaService } from "../../prisma/prisma.service";
import { MailService } from "../mail/mail.service";
import {
  attemptsExhausted,
  generateOtp,
  hashOtp,
  isOtpExpired,
  matchesOtp,
} from "./otp";

export interface RequestPasswordResetResult {
  sent: true;
  resendAfterSeconds: number;
}

@Injectable()
export class PasswordResetService {
  private readonly logger = new Logger(PasswordResetService.name);
  private readonly pepper: string;
  private readonly ttlMinutes: number;
  private readonly maxAttempts: number;
  private readonly resendCooldownSeconds: number;

  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
    private readonly mail: MailService,
  ) {
    this.pepper = this.config.getOrThrow<string>("EMAIL_OTP_PEPPER");
    this.ttlMinutes = this.config.get<number>(
      "PASSWORD_RESET_TTL_MINUTES",
      this.config.get<number>("EMAIL_OTP_TTL_MINUTES", 10),
    );
    this.maxAttempts = this.config.get<number>(
      "PASSWORD_RESET_MAX_ATTEMPTS",
      this.config.get<number>("EMAIL_OTP_MAX_ATTEMPTS", 5),
    );
    this.resendCooldownSeconds = this.config.get<number>(
      "PASSWORD_RESET_RESEND_COOLDOWN_SECONDS",
      this.config.get<number>("EMAIL_OTP_RESEND_COOLDOWN_SECONDS", 60),
    );
  }

  async request(email: string): Promise<RequestPasswordResetResult> {
    const normalized = email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({
      where: { email: normalized },
    });

    // Always return the same shape to avoid account enumeration.
    if (!user) {
      return { sent: true, resendAfterSeconds: this.resendCooldownSeconds };
    }

    const latest = await this.prisma.passwordResetCode.findFirst({
      where: { userId: user.id, consumedAt: null },
      orderBy: { createdAt: "desc" },
    });
    if (latest) {
      const retryAt =
        latest.createdAt.getTime() + this.resendCooldownSeconds * 1000;
      const retryAfterSeconds = Math.ceil((retryAt - Date.now()) / 1000);
      if (retryAfterSeconds > 0) {
        throw new AppException(
          HttpStatus.TOO_MANY_REQUESTS,
          ERROR_CODES.PASSWORD_RESET_RESEND_TOO_SOON,
          "A password reset code was sent recently. Please wait before requesting another one.",
          { retryAfterSeconds },
        );
      }
    }

    const otp = generateOtp();
    const expiresAt = new Date(Date.now() + this.ttlMinutes * 60 * 1000);
    const now = new Date();

    await this.prisma.$transaction([
      this.prisma.passwordResetCode.updateMany({
        where: { userId: user.id, consumedAt: null },
        data: { consumedAt: now },
      }),
      this.prisma.passwordResetCode.create({
        data: {
          userId: user.id,
          codeHash: hashOtp(user.id, otp, this.pepper),
          expiresAt,
        },
      }),
    ]);

    await this.deliver(user, otp, expiresAt);
    return { sent: true, resendAfterSeconds: this.resendCooldownSeconds };
  }

  async reset(input: {
    email: string;
    code: string;
    newPassword: string;
  }): Promise<{ reset: true }> {
    const email = input.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) throw this.invalidCode();

    const code = await this.prisma.passwordResetCode.findFirst({
      where: { userId: user.id, consumedAt: null },
      orderBy: { createdAt: "desc" },
    });
    if (!code) throw this.invalidCode();
    if (isOtpExpired(code.expiresAt)) {
      throw new AppException(
        HttpStatus.BAD_REQUEST,
        ERROR_CODES.PASSWORD_RESET_EXPIRED,
        "The password reset code has expired. Request a new code.",
      );
    }
    if (attemptsExhausted(code.attempts, this.maxAttempts)) {
      throw this.tooManyAttempts();
    }
    if (!matchesOtp(user.id, input.code.trim(), code.codeHash, this.pepper)) {
      const updated = await this.prisma.passwordResetCode.update({
        where: { id: code.id },
        data: { attempts: { increment: 1 } },
      });
      if (attemptsExhausted(updated.attempts, this.maxAttempts)) {
        throw this.tooManyAttempts();
      }
      throw new AppException(
        HttpStatus.BAD_REQUEST,
        ERROR_CODES.PASSWORD_RESET_INVALID,
        "The password reset code is invalid.",
        {
          attemptsRemaining: Math.max(this.maxAttempts - updated.attempts, 0),
        },
      );
    }

    const passwordHash = await hashPassword(input.newPassword);
    await this.prisma.$transaction(async (tx) => {
      const now = new Date();
      await tx.passwordResetCode.updateMany({
        where: { userId: user.id, consumedAt: null },
        data: { consumedAt: now },
      });
      await tx.user.update({
        where: { id: user.id },
        data: { passwordHash },
      });
      await tx.refreshToken.updateMany({
        where: { userId: user.id, revokedAt: null },
        data: { revokedAt: now },
      });
    });

    return { reset: true };
  }

  private async deliver(
    user: Pick<User, "id" | "email">,
    otp: string,
    expiresAt: Date,
  ): Promise<void> {
    try {
      await this.mail.sendPasswordResetOtp({
        to: user.email,
        otp,
        expiresAt,
      });
    } catch (error) {
      this.logger.error(
        { err: error, email: user.email },
        "Failed to deliver password reset code",
      );
    }
  }

  private invalidCode(): AppException {
    return new AppException(
      HttpStatus.BAD_REQUEST,
      ERROR_CODES.PASSWORD_RESET_INVALID,
      "The password reset code is invalid.",
    );
  }

  private tooManyAttempts(): AppException {
    return new AppException(
      HttpStatus.TOO_MANY_REQUESTS,
      ERROR_CODES.PASSWORD_RESET_TOO_MANY_ATTEMPTS,
      "Too many invalid password reset attempts. Request a new code.",
      { maxAttempts: this.maxAttempts },
    );
  }
}
