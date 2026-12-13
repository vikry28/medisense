import { User, UserRole } from "@prisma/client";
import { ERROR_CODES } from "../../common/constants";
import { AppException } from "../../common/errors/app.exception";
import { PrismaService } from "../../prisma/prisma.service";
import { AlertsService } from "../alerts/alerts.service";
import { AuthService } from "./auth.service";
import { EmailVerificationService } from "./email-verification.service";
import { GoogleAuthService } from "./google-auth.service";
import { PasskeyService } from "./passkey.service";
import { PasswordResetService } from "./password-reset.service";
import { TokenService } from "./token.service";

type PrismaMock = {
  user: {
    findUnique: jest.Mock;
    create: jest.Mock;
    update: jest.Mock;
  };
  socialIdentity: {
    findUnique: jest.Mock;
    create: jest.Mock;
  };
  $transaction: jest.Mock;
};

function makeUser(overrides: Partial<User> = {}): User {
  return {
    id: "user-1",
    name: "Demo User",
    email: "demo@medisense.local",
    passwordHash: "hash",
    role: UserRole.USER,
    timezone: "Asia/Jakarta",
    emailVerifiedAt: new Date("2026-01-01T00:00:00.000Z"),
    createdAt: new Date("2026-01-01T00:00:00.000Z"),
    updatedAt: new Date("2026-01-01T00:00:00.000Z"),
    ...overrides,
  };
}

describe("AuthService social and passkey auth", () => {
  let prisma: PrismaMock;
  let service: AuthService;
  let tokenService: { issueTokenPair: jest.Mock };
  let googleAuth: { verify: jest.Mock };
  let passkeys: { finishAuthentication: jest.Mock };

  beforeEach(() => {
    prisma = {
      user: {
        findUnique: jest.fn(),
        create: jest.fn(),
        update: jest.fn(),
      },
      socialIdentity: {
        findUnique: jest.fn(),
        create: jest.fn(),
      },
      $transaction: jest.fn(),
    };
    prisma.$transaction.mockImplementation(
      async (callback: (tx: PrismaMock) => Promise<unknown>) =>
        callback(prisma),
    );

    tokenService = {
      issueTokenPair: jest.fn().mockResolvedValue({
        accessToken: "access",
        refreshToken: "refresh",
        tokenType: "Bearer",
        expiresIn: 900,
      }),
    };
    googleAuth = { verify: jest.fn() };
    passkeys = { finishAuthentication: jest.fn() };

    service = new AuthService(
      prisma as unknown as PrismaService,
      tokenService as unknown as TokenService,
      { ensureDefaults: jest.fn() } as unknown as AlertsService,
      {} as EmailVerificationService,
      {} as PasswordResetService,
      googleAuth as unknown as GoogleAuthService,
      passkeys as unknown as PasskeyService,
    );
  });

  it("links an existing email account and verifies it on Google sign-in", async () => {
    const existing = makeUser({ emailVerifiedAt: null });
    prisma.socialIdentity.findUnique.mockResolvedValue(null);
    prisma.user.findUnique.mockResolvedValue(existing);
    prisma.user.update.mockResolvedValue({
      ...existing,
      emailVerifiedAt: new Date(),
    });
    prisma.socialIdentity.create.mockResolvedValue({});
    googleAuth.verify.mockResolvedValue({
      providerUserId: "google-1",
      email: existing.email,
      name: "Demo User",
    });

    const result = await service.googleLogin({ idToken: "x".repeat(32) }, {});

    expect(result.user.emailVerified).toBe(true);
    expect(result.user.hasPassword).toBe(true);
    expect(prisma.socialIdentity.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        userId: existing.id,
        provider: "GOOGLE",
        providerUserId: "google-1",
      }),
    });
    expect(tokenService.issueTokenPair).toHaveBeenCalledWith(
      expect.objectContaining({
        id: existing.id,
        emailVerifiedAt: expect.any(Date),
      }),
      {},
    );
  });

  it("creates a verified passwordless account for a new Google identity", async () => {
    const created = makeUser({
      id: "user-2",
      email: "new@medisense.local",
      passwordHash: null,
      emailVerifiedAt: new Date(),
    });
    prisma.socialIdentity.findUnique.mockResolvedValue(null);
    prisma.user.findUnique.mockResolvedValue(null);
    prisma.user.create.mockResolvedValue(created);
    googleAuth.verify.mockResolvedValue({
      providerUserId: "google-2",
      email: created.email,
      name: "New User",
    });

    const result = await service.googleLogin({ idToken: "x".repeat(32) }, {});

    expect(result.user.emailVerified).toBe(true);
    expect(result.user.hasPassword).toBe(false);
    expect(prisma.user.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        email: created.email,
        passwordHash: null,
        emailVerifiedAt: expect.any(Date),
        socialIdentities: {
          create: expect.objectContaining({ provider: "GOOGLE" }),
        },
      }),
    });
  });

  it("rejects password login for an account without a password hash", async () => {
    prisma.user.findUnique.mockResolvedValue(makeUser({ passwordHash: null }));

    await expect(
      service.login(
        { email: "demo@medisense.local", password: "Demo1234!" },
        {},
      ),
    ).rejects.toMatchObject({
      code: ERROR_CODES.CREDENTIALS_INVALID,
    } satisfies Partial<AppException>);
  });

  it("issues a token pair after a passkey assertion is verified", async () => {
    const user = makeUser();
    passkeys.finishAuthentication.mockResolvedValue(user);

    const result = await service.passkeyLogin(
      { response: { id: "credential-1" } },
      { ip: "127.0.0.1" },
    );

    expect(result.user.id).toBe(user.id);
    expect(tokenService.issueTokenPair).toHaveBeenCalledWith(user, {
      ip: "127.0.0.1",
    });
  });
});
