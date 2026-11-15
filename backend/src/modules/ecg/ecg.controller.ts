import { Controller, Get, Query } from "@nestjs/common";
import { ApiBearerAuth, ApiOperation, ApiTags } from "@nestjs/swagger";
import { CurrentUser } from "../../common/decorators/current-user.decorator";
import { AuthenticatedUser } from "../../common/types/authenticated-user";
import { EcgHistoryQueryDto, EcgLatestQueryDto } from "./dto/ecg-query.dto";
import { EcgService } from "./ecg.service";

@ApiTags("ECG")
@ApiBearerAuth()
@Controller("ecg")
export class EcgController {
  constructor(private readonly ecgService: EcgService) {}

  @Get("latest")
  @ApiOperation({ summary: "Get the latest ECG waveform batch" })
  async latest(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: EcgLatestQueryDto,
  ) {
    return { data: await this.ecgService.latest(user.id, query) };
  }

  @Get()
  @ApiOperation({ summary: "Get an ECG waveform for a time range" })
  async history(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: EcgHistoryQueryDto,
  ) {
    return { data: await this.ecgService.history(user.id, query) };
  }
}
