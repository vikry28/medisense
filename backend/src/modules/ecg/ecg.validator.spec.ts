import { downsampleMinMax } from "./ecg.service";
import { parseEcgPayload } from "./ecg.validator";

const NOW = new Date("2026-11-14T12:00:00.000Z");
const SAMPLES = Array.from({ length: 250 }, (_, index) => 2_000 + (index % 40));

function payload(overrides: Record<string, unknown> = {}) {
  return {
    deviceCode: "ESP32-001",
    messageId: "ecg-1731585600-000001",
    sequence: 10,
    timestamp: "2026-11-14T11:59:59.000Z",
    sampleRate: 250,
    samples: SAMPLES,
    leadOff: false,
    ...overrides,
  };
}

describe("parseEcgPayload", () => {
  it("normalizes a valid ECG batch", async () => {
    const result = await parseEcgPayload(
      JSON.stringify(payload()),
      "ESP32-001",
      NOW,
    );
    expect(result.deviceCode).toBe("ESP32-001");
    expect(result.sampleRate).toBe(250);
    expect(result.samples).toHaveLength(250);
    expect(result.leadOff).toBe(false);
    expect(result.measuredAt.toISOString()).toBe("2026-11-14T11:59:59.000Z");
  });

  it("defaults leadOff to false when omitted", async () => {
    const { leadOff: _leadOff, ...withoutLeadOff } = payload();
    const result = await parseEcgPayload(withoutLeadOff, "ESP32-001", NOW);
    expect(result.leadOff).toBe(false);
  });

  it("rejects payloads whose device code does not match the topic", async () => {
    await expect(
      parseEcgPayload(payload(), "ESP32-002", NOW),
    ).rejects.toMatchObject({ code: "DEVICE_MISMATCH" });
  });

  it("rejects samples outside the 12-bit ADC range", async () => {
    await expect(
      parseEcgPayload(payload({ samples: [2_000, 4_096] }), "ESP32-001", NOW),
    ).rejects.toMatchObject({ code: "INVALID_PAYLOAD" });
  });

  it("rejects an empty sample array", async () => {
    await expect(
      parseEcgPayload(payload({ samples: [] }), "ESP32-001", NOW),
    ).rejects.toMatchObject({ code: "INVALID_PAYLOAD" });
  });

  it("rejects timestamps outside the accepted window", async () => {
    await expect(
      parseEcgPayload(
        payload({ timestamp: "2026-11-01T12:00:00.000Z" }),
        "ESP32-001",
        NOW,
      ),
    ).rejects.toMatchObject({ code: "TIMESTAMP_OUT_OF_RANGE" });
  });

  it("rejects unknown fields", async () => {
    await expect(
      parseEcgPayload(payload({ unexpected: true }), "ESP32-001", NOW),
    ).rejects.toMatchObject({ code: "INVALID_PAYLOAD" });
  });

  it("rejects invalid JSON", async () => {
    await expect(
      parseEcgPayload("{not-json", "ESP32-001", NOW),
    ).rejects.toMatchObject({ code: "INVALID_JSON" });
  });
});

describe("downsampleMinMax", () => {
  it("returns the input unchanged when it fits", () => {
    expect(downsampleMinMax([1, 2, 3], 10)).toEqual([1, 2, 3]);
  });

  it("bounds the output and preserves min/max peaks", () => {
    const samples = Array.from({ length: 1_000 }, (_, index) => index % 100);
    const result = downsampleMinMax(samples, 100);
    expect(result).toHaveLength(100);
    expect(Math.max(...result)).toBe(99);
    expect(Math.min(...result)).toBe(0);
  });
});
