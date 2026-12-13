import { HttpStatus, Injectable, Logger } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { OAuth2Client } from "google-auth-library";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";

export interface GoogleIdentity {
  providerUserId: string;
  email: string;
  name?: string;
  picture?: string;
}

/**
 * Verifies Google ID tokens with google-auth-library.
 *
 * The audience list must contain every OAuth client ID that can request a
 * token for this project: the web/server client used by Android Credential
 * Manager and the iOS client used by the native Google Sign-In SDK.
 */
@Injectable()
export class GoogleAuthService {
  private readonly logger = new Logger(GoogleAuthService.name);
  private readonly client = new OAuth2Client();
  private readonly clientIds: string[];

  constructor(config: ConfigService) {
    this.clientIds = (config.get<string>("GOOGLE_CLIENT_IDS", "") ?? "")
      .split(",")
      .map((value) => value.trim())
      .filter((value) => value.length > 0);
  }

  get isConfigured(): boolean {
    return this.clientIds.length > 0;
  }

  async verify(idToken: string): Promise<GoogleIdentity> {
    if (!this.isConfigured) {
      throw new AppException(
        HttpStatus.SERVICE_UNAVAILABLE,
        ERROR_CODES.GOOGLE_NOT_CONFIGURED,
        "Google sign-in is not configured on this server.",
      );
    }

    try {
      const ticket = await this.client.verifyIdToken({
        idToken,
        audience: this.clientIds,
      });
      const payload = ticket.getPayload();
      const email = payload?.email?.trim().toLowerCase();
      if (!payload?.sub || !email) {
        throw this.invalidToken();
      }
      if (payload.email_verified !== true) {
        throw this.invalidToken();
      }

      return {
        providerUserId: payload.sub,
        email,
        name: payload.name?.trim() || undefined,
        picture: payload.picture,
      };
    } catch (error) {
      if (error instanceof AppException) throw error;
      this.logger.warn({ err: error }, "Google ID token verification failed");
      throw this.invalidToken();
    }
  }

  private invalidToken(): AppException {
    return AppException.unauthorized(
      ERROR_CODES.GOOGLE_TOKEN_INVALID,
      "The Google ID token is invalid or has expired.",
    );
  }
}
