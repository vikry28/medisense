import {
  Injectable,
  Logger,
  OnModuleDestroy,
  OnModuleInit,
} from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { PrismaService } from "../../prisma/prisma.service";

@Injectable()
export class EcgRetentionService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(EcgRetentionService.name);
  private timer?: NodeJS.Timeout;

  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
  ) {}

  onModuleInit(): void {
    const intervalMs = this.config.get<number>(
      "ECG_RETENTION_SWEEP_INTERVAL_MS",
      3_600_000,
    );
    this.timer = setInterval(() => void this.sweep(), intervalMs);
    this.timer.unref();
  }

  onModuleDestroy(): void {
    if (this.timer) {
      clearInterval(this.timer);
    }
  }

  async sweep(): Promise<void> {
    const retentionHours = this.config.get<number>("ECG_RETENTION_HOURS", 24);
    const cutoff = new Date(Date.now() - retentionHours * 60 * 60 * 1000);

    try {
      const result = await this.prisma.ecgBatch.deleteMany({
        where: { measuredAt: { lt: cutoff } },
      });
      if (result.count > 0) {
        this.logger.log(
          `Deleted ${result.count} ECG batch(es) older than ${retentionHours}h`,
        );
      }
    } catch (error) {
      this.logger.error({ err: error }, "ECG retention sweep failed");
    }
  }
}
