import { PrismaService } from "../../prisma/prisma.service";
import { DevicesService } from "../devices/devices.service";
import { MeasurementParameterFilter } from "./dto/list-measurements-query.dto";
import { SeriesQueryDto } from "./dto/series-query.dto";
import { MeasurementsService } from "./measurements.service";

const USER_ID = "11111111-1111-1111-1111-111111111111";
const DEVICE_ID = "22222222-2222-2222-2222-222222222222";

function createService() {
  const prisma = {
    $queryRaw: jest.fn().mockResolvedValue([]),
  };
  const devices = {
    assertAccess: jest.fn().mockResolvedValue(undefined),
  };

  const service = new MeasurementsService(
    prisma as unknown as PrismaService,
    devices as unknown as DevicesService,
  );

  return { service, prisma, devices };
}

function query(overrides: Partial<SeriesQueryDto> = {}): SeriesQueryDto {
  return {
    from: "2026-12-11T00:00:00.000Z",
    to: "2026-12-11T01:00:00.000Z",
    bucket: "5m",
    ...overrides,
  };
}

function rawSqlText(call: unknown): string {
  const sql = call as { strings?: readonly string[] };
  return (sql.strings ?? []).join("?");
}

describe("MeasurementsService.series", () => {
  it("filters by the real database column for the selected parameter", async () => {
    const { service, prisma } = createService();

    await service.series(
      USER_ID,
      query({ parameter: MeasurementParameterFilter.HEART_RATE }),
    );

    expect(prisma.$queryRaw).toHaveBeenCalledTimes(1);
    const text = rawSqlText(prisma.$queryRaw.mock.calls[0][0]);
    expect(text).toContain('"heart_rate" IS NOT NULL');
    expect(text).not.toContain('"heartRate" IS NOT NULL');
  });

  it("maps every filterable parameter to its snake_case column", async () => {
    const cases: Array<[string, string]> = [
      ["HEART_RATE", '"heart_rate"'],
      ["SPO2", '"spo2"'],
      ["TEMPERATURE", '"temperature"'],
    ];

    for (const [parameter, column] of cases) {
      const { service, prisma } = createService();
      await service.series(
        USER_ID,
        query({ parameter: parameter as MeasurementParameterFilter }),
      );

      const text = rawSqlText(prisma.$queryRaw.mock.calls[0][0]);
      expect(text).toContain(`${column} IS NOT NULL`);
    }
  });

  it("scopes the query to the user and optional device without filtering a column", async () => {
    const { service, prisma, devices } = createService();

    await service.series(USER_ID, query({ deviceId: DEVICE_ID }));

    expect(devices.assertAccess).toHaveBeenCalledWith(USER_ID, DEVICE_ID);
    const text = rawSqlText(prisma.$queryRaw.mock.calls[0][0]);
    expect(text).toContain('"user_id" =');
    expect(text).toContain('"device_id" =');
    expect(text).not.toContain("IS NOT NULL");
  });
});
