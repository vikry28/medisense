import {
  Body,
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
  Post,
} from "@nestjs/common";
import { ApiBearerAuth, ApiOperation, ApiTags } from "@nestjs/swagger";
import { CurrentUser } from "../../common/decorators/current-user.decorator";
import { AuthenticatedUser } from "../../common/types/authenticated-user";
import { DeviceTokensService } from "./device-tokens.service";
import { RegisterDeviceTokenDto } from "./dto/register-device-token.dto";
import { UnregisterDeviceTokenDto } from "./dto/unregister-device-token.dto";

@ApiTags("Notifications")
@ApiBearerAuth()
@Controller("notifications/device-tokens")
export class NotificationsController {
  constructor(private readonly deviceTokens: DeviceTokensService) {}

  @Post()
  @ApiOperation({ summary: "Register a push notification device token" })
  async register(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: RegisterDeviceTokenDto,
  ) {
    return { data: await this.deviceTokens.register(user.id, dto) };
  }

  @Delete()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: "Unregister a push notification device token" })
  async unregister(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: UnregisterDeviceTokenDto,
  ): Promise<void> {
    await this.deviceTokens.unregister(user.id, dto.token);
  }
}
