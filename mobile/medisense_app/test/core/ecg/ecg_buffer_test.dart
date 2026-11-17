import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/ecg/ecg_buffer.dart';
import 'package:medisense_app/core/models/ecg.dart';

EcgBatch _batch({
  required String id,
  required DateTime measuredAt,
  int sampleCount = 250,
  int sampleRate = 250,
  bool leadOff = false,
}) {
  return EcgBatch(
    id: id,
    deviceId: 'device-1',
    messageId: id,
    sampleRate: sampleRate,
    unit: 'adc',
    samples: List<int>.generate(sampleCount, (int index) => index),
    leadOff: leadOff,
    measuredAt: measuredAt,
    receivedAt: measuredAt,
  );
}

void main() {
  final DateTime start = DateTime.utc(2026, 1, 1, 12);

  test('appends batches and trims the rolling window', () {
    final EcgBuffer buffer = EcgBuffer(capacity: 12);

    buffer.append(_batch(id: 'a', measuredAt: start, sampleCount: 8));
    final bool appended = buffer.append(
      _batch(
        id: 'b',
        measuredAt: start.add(const Duration(seconds: 1)),
        sampleCount: 8,
      ),
    );

    expect(appended, isTrue);
    expect(buffer.length, 12);
    expect(buffer.samples.first, 4);
    expect(buffer.samples.last, 7);
    expect(buffer.sampleRate, 250);
  });

  test('ignores duplicate message ids', () {
    final EcgBuffer buffer = EcgBuffer();
    final EcgBatch batch = _batch(id: 'same', measuredAt: start);

    expect(buffer.append(batch), isTrue);
    expect(buffer.append(batch), isFalse);
    expect(buffer.length, 250);
  });

  test('detects a gap when batches arrive late', () {
    final EcgBuffer buffer = EcgBuffer();

    buffer.append(_batch(id: 'a', measuredAt: start, sampleCount: 250));
    buffer.append(
      _batch(
        id: 'b',
        measuredAt: start.add(const Duration(seconds: 5)),
        sampleCount: 250,
      ),
    );

    expect(buffer.hasGap, isTrue);
    buffer.acknowledgeGap();
    expect(buffer.hasGap, isFalse);
  });

  test('ignores stale batches', () {
    final EcgBuffer buffer = EcgBuffer();

    buffer.append(_batch(id: 'new', measuredAt: start));
    final bool appended = buffer.append(
      _batch(id: 'old', measuredAt: start.subtract(const Duration(seconds: 5))),
    );

    expect(appended, isFalse);
    expect(buffer.length, 250);
  });

  test('load replaces the window without marking a gap', () {
    final EcgBuffer buffer = EcgBuffer(capacity: 5);

    buffer.load(<int>[1, 2, 3, 4, 5, 6, 7], rate: 100, leadOff: true);

    expect(buffer.samples, <int>[3, 4, 5, 6, 7]);
    expect(buffer.sampleRate, 100);
    expect(buffer.leadOff, isTrue);
    expect(buffer.windowDuration, const Duration(milliseconds: 50));
  });
}
