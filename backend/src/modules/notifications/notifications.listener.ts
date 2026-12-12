import { Injectable, Logger } from "@nestjs/common";
import { OnEvent } from "@nestjs/event-emitter";
import { EVENTS } from "../../common/events";
import { PushService } from "./push.service";

interface AlertCreatedEvent {
  userId: string;
  alert: {
    id: string;
    parameter: string;
    message: string;
    direction?: string | null;
    value?: number | null;
  };
}

const PARAMETER_TITLE: Record<string, string> = {
  HEART_RATE: "Denyut jantung tidak normal",
  SPO2: "Saturasi oksigen rendah",
  TEMPERATURE: "Suhu tubuh tidak normal",
  DEVICE_CONNECTION: "Perangkat terputus",
};

@Injectable()
export class NotificationsListener {
  private readonly logger = new Logger(NotificationsListener.name);

  constructor(private readonly push: PushService) {}

  @OnEvent(EVENTS.ALERT_CREATED)
  async onAlertCreated(event: AlertCreatedEvent): Promise<void> {
    if (!this.push.isEnabled) {
      return;
    }

    const title =
      PARAMETER_TITLE[event.alert.parameter] ?? "Peringatan MediSense";
    const body = event.alert.message;

    try {
      await this.push.sendToUser(event.userId, {
        title,
        body,
        data: {
          type: "alert",
          alertId: event.alert.id,
          parameter: event.alert.parameter,
          ...(event.alert.direction
            ? { direction: event.alert.direction }
            : {}),
        },
      });
    } catch (error) {
      this.logger.error(
        `Failed to dispatch alert push ${event.alert.id}: ${(error as Error).message}`,
      );
    }
  }
}
