import { Module } from "@nestjs/common";
import { DeviceTokensService } from "./device-tokens.service";
import { NotificationsController } from "./notifications.controller";
import { NotificationsListener } from "./notifications.listener";
import { PushService } from "./push.service";

@Module({
  controllers: [NotificationsController],
  providers: [DeviceTokensService, PushService, NotificationsListener],
  exports: [DeviceTokensService, PushService],
})
export class NotificationsModule {}
