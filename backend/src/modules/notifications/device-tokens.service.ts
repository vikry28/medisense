import { Injectable, Logger } from "@nestjs/common";
import { PrismaService } from "../../prisma/prisma.service";
import { RegisterDeviceTokenDto } from "./dto/register-device-token.dto";

@Injectable()
export class DeviceTokensService {
  private readonly logger = new Logger(DeviceTokensService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Registers (or refreshes) a push token for the current user. Tokens are
   * globally unique; re-registering an existing token simply transfers it to
   * the current user, which keeps shared devices from leaking notifications.
   *
   * Push registration is best-effort: a missing migration or an out-of-date
   * Prisma client must never turn into a 500 for the mobile client.
   */
  async register(userId: string, dto: RegisterDeviceTokenDto) {
    const model = this.model();
    if (!model) {
      this.logger.warn(
        "Prisma client has no deviceToken model; run `prisma generate`. Skipping push token registration.",
      );
      return { id: null as string | null, platform: dto.platform };
    }

    try {
      const token = await model.upsert({
        where: { token: dto.token },
        create: {
          userId,
          token: dto.token,
          platform: dto.platform,
        },
        update: {
          userId,
          platform: dto.platform,
        },
      });

      return { id: token.id, platform: token.platform };
    } catch (error) {
      this.logDegraded("register", error);
      return { id: null as string | null, platform: dto.platform };
    }
  }

  async unregister(userId: string, token: string): Promise<void> {
    const model = this.model();
    if (!model) return;
    try {
      await model.deleteMany({ where: { userId, token } });
    } catch (error) {
      this.logDegraded("unregister", error);
    }
  }

  async listTokensForUser(userId: string): Promise<string[]> {
    const model = this.model();
    if (!model) return [];
    try {
      const rows = await model.findMany({
        where: { userId },
        select: { token: true },
      });
      return rows.map((row) => row.token);
    } catch (error) {
      this.logDegraded("list", error);
      return [];
    }
  }

  private model(): PrismaDeviceTokenDelegate | undefined {
    return (
      this.prisma as unknown as {
        deviceToken?: PrismaDeviceTokenDelegate;
      }
    ).deviceToken;
  }

  private logDegraded(action: string, error: unknown): void {
    const code = (error as { code?: string })?.code;
    if (code === "P2021") {
      this.logger.warn(
        `device_tokens table is missing; skipping push token ${action}. Run Prisma migrations.`,
      );
      return;
    }
    this.logger.warn(
      `Push token ${action} failed: ${(error as Error)?.message ?? error}`,
    );
  }
}

interface PrismaDeviceTokenDelegate {
  upsert(args: {
    where: { token: string };
    create: { userId: string; token: string; platform: string };
    update: { userId: string; platform: string };
  }): Promise<{ id: string; platform: string }>;
  deleteMany(args: {
    where: { userId: string; token: string };
  }): Promise<unknown>;
  findMany(args: {
    where: { userId: string };
    select: { token: true };
  }): Promise<Array<{ token: string }>>;
}
