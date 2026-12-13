import { HttpStatus, Injectable } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { User } from "@prisma/client";
import {
  AuthenticationResponseJSON,
  AuthenticatorTransportFuture,
  PublicKeyCredentialCreationOptionsJSON,
  PublicKeyCredentialRequestOptionsJSON,
  RegistrationResponseJSON,
  generateAuthenticationOptions,
  generateRegistrationOptions,
  verifyAuthenticationResponse,
  verifyRegistrationResponse,
} from "@simplewebauthn/server";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";
import { PrismaService } from "../../prisma/prisma.service";

const CHALLENGE_TYPE_REGISTRATION = "registration";
const CHALLENGE_TYPE_AUTHENTICATION = "authentication";

export interface PasskeyRegistrationOptions {
  options: PublicKeyCredentialCreationOptionsJSON;
}

export interface PasskeyAuthenticationOptions {
  options: PublicKeyCredentialRequestOptionsJSON;
}

export interface PasskeyRegistrationResult {
  registered: true;
  credentialId: string;
}

@Injectable()
export class PasskeyService {
  private readonly enabled: boolean;
  private readonly rpId: string;
  private readonly rpName: string;
  private readonly origins: string[];
  private readonly challengeTtlSeconds: number;

  constructor(
    private readonly prisma: PrismaService,
    config: ConfigService,
  ) {
    this.enabled = config.get<boolean>("WEBAUTHN_ENABLED", false);
    this.rpId = config.get<string>("WEBAUTHN_RP_ID", "medisense.local");
    this.rpName = config.get<string>("WEBAUTHN_RP_NAME", "MediSense");
    this.origins = (config.get<string>("WEBAUTHN_ORIGINS", "") ?? "")
      .split(",")
      .map((value) => value.trim())
      .filter((value) => value.length > 0);
    this.challengeTtlSeconds = config.get<number>(
      "WEBAUTHN_CHALLENGE_TTL_SECONDS",
      300,
    );
  }

  get isConfigured(): boolean {
    return this.enabled;
  }

  async startRegistration(
    user: Pick<User, "id" | "email" | "name">,
  ): Promise<PasskeyRegistrationOptions> {
    this.assertConfigured();

    const existing = await this.prisma.webAuthnCredential.findMany({
      where: { userId: user.id },
      select: { credentialId: true, transports: true },
    });

    const options = await generateRegistrationOptions({
      rpName: this.rpName,
      rpID: this.rpId,
      userID: new TextEncoder().encode(user.id),
      userName: user.email,
      userDisplayName: user.name,
      attestationType: "none",
      excludeCredentials: existing.map((credential) => ({
        id: credential.credentialId,
        transports: credential.transports as AuthenticatorTransportFuture[],
      })),
      authenticatorSelection: {
        residentKey: "preferred",
        userVerification: "preferred",
      },
      supportedAlgorithmIDs: [-7, -257],
    });

    await this.storeChallenge(
      options.challenge,
      CHALLENGE_TYPE_REGISTRATION,
      user.id,
    );
    return { options };
  }

  async finishRegistration(
    userId: string,
    response: RegistrationResponseJSON,
    name?: string,
  ): Promise<PasskeyRegistrationResult> {
    this.assertConfigured();
    const expectedChallenge = await this.consumeChallenge(
      response.response.clientDataJSON,
      CHALLENGE_TYPE_REGISTRATION,
      userId,
    );

    let verification: Awaited<ReturnType<typeof verifyRegistrationResponse>>;
    try {
      verification = await verifyRegistrationResponse({
        response,
        expectedChallenge,
        expectedOrigin: this.origins,
        expectedRPID: this.rpId,
        requireUserVerification: false,
      });
    } catch {
      throw this.verificationFailed();
    }

    if (!verification.verified) {
      throw this.verificationFailed();
    }

    const { credential, credentialDeviceType, credentialBackedUp } =
      verification.registrationInfo;

    try {
      await this.prisma.webAuthnCredential.create({
        data: {
          userId,
          credentialId: credential.id,
          publicKey: Buffer.from(credential.publicKey),
          counter: BigInt(credential.counter),
          transports: (response.response.transports ??
            []) as AuthenticatorTransportFuture[],
          name: name?.trim().slice(0, 64) || null,
          deviceType: credentialDeviceType,
          backedUp: credentialBackedUp,
        },
      });
    } catch (error) {
      if (
        typeof error === "object" &&
        error !== null &&
        "code" in error &&
        error.code === "P2002"
      ) {
        throw AppException.conflict(
          ERROR_CODES.CONFLICT,
          "This passkey is already registered.",
        );
      }
      throw error;
    }

    return { registered: true, credentialId: credential.id };
  }

  async startAuthentication(): Promise<PasskeyAuthenticationOptions> {
    this.assertConfigured();
    const options = await generateAuthenticationOptions({
      rpID: this.rpId,
      allowCredentials: [],
      userVerification: "preferred",
    });

    await this.storeChallenge(
      options.challenge,
      CHALLENGE_TYPE_AUTHENTICATION,
      null,
    );
    return { options };
  }

  async finishAuthentication(
    response: AuthenticationResponseJSON,
  ): Promise<User> {
    this.assertConfigured();
    const expectedChallenge = await this.consumeChallenge(
      response.response.clientDataJSON,
      CHALLENGE_TYPE_AUTHENTICATION,
    );

    const credential = await this.prisma.webAuthnCredential.findUnique({
      where: { credentialId: response.id },
      include: { user: true },
    });
    if (!credential) {
      throw AppException.unauthorized(
        ERROR_CODES.PASSKEY_CREDENTIAL_NOT_FOUND,
        "This passkey is not registered for any account.",
      );
    }

    let verification: Awaited<ReturnType<typeof verifyAuthenticationResponse>>;
    try {
      verification = await verifyAuthenticationResponse({
        response,
        expectedChallenge,
        expectedOrigin: this.origins,
        expectedRPID: this.rpId,
        credential: {
          id: credential.credentialId,
          publicKey: Uint8Array.from(credential.publicKey),
          counter: Number(credential.counter),
          transports: credential.transports as AuthenticatorTransportFuture[],
        },
        requireUserVerification: false,
      });
    } catch {
      throw this.verificationFailed();
    }

    if (!verification.verified) {
      throw this.verificationFailed();
    }

    await this.prisma.webAuthnCredential.update({
      where: { id: credential.id },
      data: {
        counter: BigInt(verification.authenticationInfo.newCounter),
        lastUsedAt: new Date(),
        deviceType: verification.authenticationInfo.credentialDeviceType,
        backedUp: verification.authenticationInfo.credentialBackedUp,
      },
    });

    return credential.user;
  }

  private async storeChallenge(
    challenge: string,
    type: string,
    userId: string | null,
  ): Promise<void> {
    const now = new Date();
    await this.prisma.webAuthnChallenge.deleteMany({
      where: { expiresAt: { lt: now } },
    });
    await this.prisma.webAuthnChallenge.create({
      data: {
        challenge,
        type,
        userId,
        expiresAt: new Date(now.getTime() + this.challengeTtlSeconds * 1000),
      },
    });
  }

  private async consumeChallenge(
    clientDataJSON: string,
    type: string,
    userId?: string,
  ): Promise<string> {
    let challenge: string | undefined;
    try {
      const clientData = JSON.parse(
        Buffer.from(clientDataJSON, "base64url").toString("utf8"),
      ) as { challenge?: unknown };
      if (typeof clientData.challenge === "string") {
        challenge = clientData.challenge;
      }
    } catch {
      throw this.invalidChallenge();
    }

    if (!challenge) throw this.invalidChallenge();

    const stored = await this.prisma.webAuthnChallenge.findUnique({
      where: { challenge },
    });
    if (
      !stored ||
      stored.type !== type ||
      stored.expiresAt.getTime() <= Date.now() ||
      (type === CHALLENGE_TYPE_REGISTRATION && stored.userId !== userId)
    ) {
      throw this.invalidChallenge();
    }

    const consumed = await this.prisma.webAuthnChallenge.deleteMany({
      where: { id: stored.id },
    });
    if (consumed.count !== 1) {
      throw this.invalidChallenge();
    }

    return stored.challenge;
  }

  private assertConfigured(): void {
    if (!this.enabled) {
      throw new AppException(
        HttpStatus.SERVICE_UNAVAILABLE,
        ERROR_CODES.PASSKEY_NOT_CONFIGURED,
        "Passkey sign-in is not configured on this server.",
      );
    }
  }

  private invalidChallenge(): AppException {
    return AppException.badRequest(
      ERROR_CODES.PASSKEY_CHALLENGE_INVALID,
      "The passkey challenge is invalid or has expired. Try again.",
    );
  }

  private verificationFailed(): AppException {
    return AppException.unauthorized(
      ERROR_CODES.PASSKEY_VERIFICATION_FAILED,
      "The passkey could not be verified.",
    );
  }
}
