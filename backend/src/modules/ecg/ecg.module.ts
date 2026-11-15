import { Module } from "@nestjs/common";
import { DevicesModule } from "../devices/devices.module";
import { EcgController } from "./ecg.controller";
import { EcgIngestionService } from "./ecg-ingestion.service";
import { EcgRetentionService } from "./ecg-retention.service";
import { EcgService } from "./ecg.service";

@Module({
  imports: [DevicesModule],
  controllers: [EcgController],
  providers: [EcgService, EcgIngestionService, EcgRetentionService],
  exports: [EcgService, EcgIngestionService],
})
export class EcgModule {}
