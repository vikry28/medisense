import { Injectable, Logger, OnModuleInit } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { App, cert, getApps, initializeApp } from "firebase-admin/app";
import {
  BatchResponse,
  MulticastMessage,
  getMessaging,
} from "firebase-admin/messaging";
import { PrismaService } from "../../prisma/prisma.service";
import { DeviceTokensService } from "./device-tokens.service";

export interface PushPayload {
  title: string;
  body: string;
  data?: Record<string, string>;
}

@Injectable()
export class PushService implements OnModuleInit {
  private readonly logger = new Logger(PushService.name);
  private app: App | null = null;
  private enabled = false;

  constructor(
    private readonly config: ConfigService,
    private readonly prisma: PrismaService,
    private readonly deviceTokens: DeviceTokensService,
  ) {}

  onModuleInit(): void {
    this.enabled = this.config.get<boolean>("FCM_ENABLED", false);
    if (!this.enabled) {
      this.logger.log("FCM push disabled (FCM_ENABLED=false).");
      return;
    }

    const projectId = this.config.get<string>("FIREBASE_PROJECT_ID");
    const clientEmail = this.config.get<string>("FIREBASE_CLIENT_EMAIL");
    const privateKeyRaw = this.config.get<string>("FIREBASE_PRIVATE_KEY");

    if (!projectId || !clientEmail || !privateKeyRaw) {
      this.enabled = false;
      this.logger.warn(
        "FCM_ENABLED=true but Firebase credentials are incomplete; push disabled.",
      );
      return;
    }

    // Firebase private keys are often supplied with escaped newlines.
    const privateKey = privateKeyRaw.replace(/\\n/g, "\n");
    this.app =
      getApps()[0] ??
      initializeApp({
        credential: cert({ projectId, clientEmail, privateKey }),
      });
    this.logger.log("FCM push enabled.");
  }

  get isEnabled(): boolean {
    return this.enabled && this.app !== null;
  }

  async sendToUser(userId: string, payload: PushPayload): Promise<void> {
    if (!this.isEnabled) {
      return;
    }
    const tokens = await this.deviceTokens.listTokensForUser(userId);
    if (tokens.length === 0) {
      return;
    }

    const message: MulticastMessage = {
      tokens,
      notification: { title: payload.title, body: payload.body },
      data: payload.data ?? {},
      android: {
        priority: "high",
        notification: { channelId: "medisense_alerts" },
      },
      apns: {
        payload: { aps: { sound: "default", badge: 1 } },
      },
    };

    try {
      const response = await getMessaging(this.app!).sendEachForMulticast(
        message,
      );
      await this.pruneInvalidTokens(tokens, response);
    } catch (error) {
      this.logger.error(
        `Failed to send FCM push to user ${userId}: ${(error as Error).message}`,
      );
    }
  }

  private async pruneInvalidTokens(
    tokens: string[],
    response: BatchResponse,
  ): Promise<void> {
    const stale: string[] = [];
    response.responses.forEach((result, index) => {
      const code = result.error?.code;
      if (
        code === "messaging/registration-token-not-registered" ||
        code === "messaging/invalid-registration-token"
      ) {
        stale.push(tokens[index]);
      }
    });
    if (stale.length > 0) {
      await this.prisma.deviceToken.deleteMany({
        where: { token: { in: stale } },
      });
    }
  }
}
