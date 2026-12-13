import { HttpStatus, Injectable } from "@nestjs/common";
import { Prisma, SocialProvider, User } from "@prisma/client";
import {
  AuthenticationResponseJSON,
  RegistrationResponseJSON,
} from "@simplewebauthn/server";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";
import { hashPassword, verifyPassword } from "../../common/utils/password";
import { PrismaService } from "../../prisma/prisma.service";
import { AlertsService } from "../alerts/alerts.service";
import { ForgotPasswordDto } from "./dto/forgot-password.dto";
import { GoogleLoginDto } from "./dto/google-login.dto";
import { LoginDto } from "./dto/login.dto";
import {
  PasskeyLoginVerifyDto,
  PasskeyRegisterVerifyDto,
} from "./dto/passkey.dto";
import { RegisterDto } from "./dto/register.dto";
import { ResendVerificationDto } from "./dto/resend-verification.dto";
import { ResetPasswordDto } from "./dto/reset-password.dto";
import { VerifyEmailDto } from "./dto/verify-email.dto";
import {
  EmailVerificationService,
  ResendVerificationResult,
} from "./email-verification.service";
import { GoogleAuthService, GoogleIdentity } from "./google-auth.service";
import {
  PasskeyAuthenticationOptions,
  PasskeyRegistrationOptions,
  PasskeyRegistrationResult,
  PasskeyService,
} from "./passkey.service";
import {
  PasswordResetService,
  RequestPasswordResetResult,
} from "./password-reset.service";
import {
  TokenMeta,
  TokenPair,
  TokenService,
  toPublicUser,
} from "./token.service";

export interface AuthResult {
  user: ReturnType<typeof toPublicUser>;
  tokens: TokenPair;
}

export interface RegistrationResult {
  user: ReturnType<typeof toPublicUser>;
  verificationRequired: true;
  resendAfterSeconds: number;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tokenService: TokenService,
    private readonly alertsService: AlertsService,
    private readonly emailVerification: EmailVerificationService,
    private readonly passwordReset: PasswordResetService,
    private readonly googleAuth: GoogleAuthService,
    private readonly passkeys: PasskeyService,
  ) {}

  async register(dto: RegisterDto): Promise<RegistrationResult> {
    const email = dto.email.trim().toLowerCase();
    const existing = await this.prisma.user.findUnique({ where: { email } });
    if (existing) {
      throw AppException.conflict(
        ERROR_CODES.EMAIL_TAKEN,
        "An account with this email already exists.",
      );
    }

    const passwordHash = await hashPassword(dto.password);

    let user: User;
    try {
      user = await this.prisma.$transaction(async (tx) => {
        const created = await tx.user.create({
          data: {
            name: dto.name.trim(),
            email,
            passwordHash,
          },
        });
        await this.alertsService.ensureDefaults(created.id, tx);
        return created;
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === "P2002"
      ) {
        throw AppException.conflict(
          ERROR_CODES.EMAIL_TAKEN,
          "An account with this email already exists.",
        );
      }
      throw error;
    }

    const issued = await this.emailVerification.issueForUser(user);

    return {
      user: toPublicUser(user),
      verificationRequired: true,
      resendAfterSeconds: issued.resendAfterSeconds,
    };
  }

  async login(dto: LoginDto, meta: TokenMeta): Promise<AuthResult> {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email.trim().toLowerCase() },
    });

    if (
      !user ||
      !user.passwordHash ||
      !(await verifyPassword(user.passwordHash, dto.password))
    ) {
      throw AppException.unauthorized(
        ERROR_CODES.CREDENTIALS_INVALID,
        "Invalid email or password.",
      );
    }

    if (!user.emailVerifiedAt) {
      throw new AppException(
        HttpStatus.FORBIDDEN,
        ERROR_CODES.EMAIL_NOT_VERIFIED,
        "Please verify your email address before logging in.",
        {
          email: user.email,
          resendAfterSeconds: this.emailVerification.getResendCooldownSeconds(),
        },
      );
    }

    return {
      user: toPublicUser(user),
      tokens: await this.tokenService.issueTokenPair(user, meta),
    };
  }

  async verifyEmail(dto: VerifyEmailDto, meta: TokenMeta): Promise<AuthResult> {
    const user = await this.emailVerification.verify(dto.email, dto.otp);
    return {
      user: toPublicUser(user),
      tokens: await this.tokenService.issueTokenPair(user, meta),
    };
  }

  async resendVerification(
    dto: ResendVerificationDto,
  ): Promise<ResendVerificationResult> {
    return this.emailVerification.resend(dto.email);
  }

  async refresh(refreshToken: string, meta: TokenMeta): Promise<TokenPair> {
    return this.tokenService.rotate(refreshToken, meta);
  }

  async logout(refreshToken: string): Promise<void> {
    await this.tokenService.revoke(refreshToken);
  }

  async logoutAll(userId: string): Promise<void> {
    await this.tokenService.revokeAll(userId);
  }

  async requestPasswordReset(
    dto: ForgotPasswordDto,
  ): Promise<RequestPasswordResetResult> {
    return this.passwordReset.request(dto.email);
  }

  async resetPassword(dto: ResetPasswordDto) {
    return this.passwordReset.reset(dto);
  }

  async googleLogin(dto: GoogleLoginDto, meta: TokenMeta): Promise<AuthResult> {
    const identity = await this.googleAuth.verify(dto.idToken);
    const user = await this.resolveGoogleUser(identity);
    return {
      user: toPublicUser(user),
      tokens: await this.tokenService.issueTokenPair(user, meta),
    };
  }

  async startPasskeyRegistration(
    userId: string,
  ): Promise<PasskeyRegistrationOptions> {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      throw AppException.notFound(ERROR_CODES.NOT_FOUND, "User not found.");
    }
    return this.passkeys.startRegistration(user);
  }

  async finishPasskeyRegistration(
    userId: string,
    dto: PasskeyRegisterVerifyDto,
  ): Promise<PasskeyRegistrationResult> {
    return this.passkeys.finishRegistration(
      userId,
      dto.response as unknown as RegistrationResponseJSON,
      dto.name,
    );
  }

  async startPasskeyLogin(): Promise<PasskeyAuthenticationOptions> {
    return this.passkeys.startAuthentication();
  }

  async passkeyLogin(
    dto: PasskeyLoginVerifyDto,
    meta: TokenMeta,
  ): Promise<AuthResult> {
    const user = await this.passkeys.finishAuthentication(
      dto.response as unknown as AuthenticationResponseJSON,
    );
    return {
      user: toPublicUser(user),
      tokens: await this.tokenService.issueTokenPair(user, meta),
    };
  }

  /**
   * Resolves a Google identity to a local user without leaking whether the
   * email already had an account. A verified Google email proves ownership,
   * so existing unverified accounts are linked and marked verified.
   */
  private async resolveGoogleUser(identity: GoogleIdentity): Promise<User> {
    const linked = await this.findBySocialIdentity(identity);
    if (linked) return linked;

    const byEmail = await this.prisma.user.findUnique({
      where: { email: identity.email },
    });
    if (byEmail) {
      await this.linkGoogleIdentity(byEmail.id, identity);
      return this.markEmailVerified(byEmail);
    }

    try {
      return await this.prisma.$transaction(async (tx) => {
        const created = await tx.user.create({
          data: {
            name: (identity.name || identity.email.split("@")[0]).slice(0, 100),
            email: identity.email,
            passwordHash: null,
            emailVerifiedAt: new Date(),
            socialIdentities: {
              create: {
                provider: SocialProvider.GOOGLE,
                providerUserId: identity.providerUserId,
                email: identity.email,
              },
            },
          },
        });
        await this.alertsService.ensureDefaults(created.id, tx);
        return created;
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === "P2002"
      ) {
        const retry = await this.findBySocialIdentity(identity);
        if (retry) return retry;
        const retryByEmail = await this.prisma.user.findUnique({
          where: { email: identity.email },
        });
        if (retryByEmail) {
          await this.linkGoogleIdentity(retryByEmail.id, identity);
          return this.markEmailVerified(retryByEmail);
        }
      }
      throw error;
    }
  }

  private async findBySocialIdentity(
    identity: GoogleIdentity,
  ): Promise<User | null> {
    const found = await this.prisma.socialIdentity.findUnique({
      where: {
        provider_providerUserId: {
          provider: SocialProvider.GOOGLE,
          providerUserId: identity.providerUserId,
        },
      },
      include: { user: true },
    });
    return found?.user ?? null;
  }

  private async linkGoogleIdentity(
    userId: string,
    identity: GoogleIdentity,
  ): Promise<void> {
    try {
      await this.prisma.socialIdentity.create({
        data: {
          userId,
          provider: SocialProvider.GOOGLE,
          providerUserId: identity.providerUserId,
          email: identity.email,
        },
      });
    } catch (error) {
      if (!(
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === "P2002"
      )) {
        throw error;
      }
    }
  }

  private async markEmailVerified(user: User): Promise<User> {
    if (user.emailVerifiedAt) return user;
    return this.prisma.user.update({
      where: { id: user.id },
      data: { emailVerifiedAt: new Date() },
    });
  }
}
