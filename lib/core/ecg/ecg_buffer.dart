import 'dart:math' as math;

import '../config/app_config.dart';
import '../models/ecg.dart';

class EcgBuffer {
  EcgBuffer({
    this.capacity = AppConfig.ecgMaxSamples,
    this.maxRememberedIds = 64,
  });

  final int capacity;
  final int maxRememberedIds;

  final List<int> _samples = <int>[];
  final List<String> _recentIds = <String>[];

  int? sampleRate;
  bool leadOff = false;
  bool hasGap = false;
  DateTime? lastMeasuredAt;
  DateTime? lastReceivedAt;

  int get length => _samples.length;

  bool get isEmpty => _samples.isEmpty;

  List<int> get samples => List<int>.unmodifiable(_samples);

  int get minValue => _samples.isEmpty ? 0 : _samples.reduce(math.min);

  int get maxValue => _samples.isEmpty ? 0 : _samples.reduce(math.max);

  Duration get windowDuration {
    final rate = sampleRate;
    if (rate == null || rate <= 0) return Duration.zero;
    return Duration(milliseconds: (_samples.length * 1000 / rate).round());
  }

  bool append(EcgBatch batch) {
    if (batch.samples.isEmpty) {
      sampleRate ??= batch.sampleRate;
      return false;
    }
    if (batch.messageId.isNotEmpty && _recentIds.contains(batch.messageId)) {
      return false;
    }
    if (_isStale(batch)) return false;

    _detectGap(batch);

    sampleRate = batch.sampleRate > 0 ? batch.sampleRate : sampleRate;
    leadOff = batch.leadOff;
    lastMeasuredAt = batch.measuredAt;
    lastReceivedAt = batch.receivedAt;

    _samples.addAll(batch.samples);
    if (_samples.length > capacity) {
      _samples.removeRange(0, _samples.length - capacity);
    }

    if (batch.messageId.isNotEmpty) {
      _recentIds.add(batch.messageId);
      if (_recentIds.length > maxRememberedIds) _recentIds.removeAt(0);
    }
    return true;
  }

  void load(List<int> values, {int? rate, bool leadOff = false}) {
    reset();
    sampleRate = rate ?? sampleRate;
    this.leadOff = leadOff;
    if (values.isEmpty) return;
    final start = values.length > capacity ? values.length - capacity : 0;
    _samples.addAll(values.sublist(start));
  }

  void reset() {
    _samples.clear();
    _recentIds.clear();
    leadOff = false;
    hasGap = false;
    lastMeasuredAt = null;
    lastReceivedAt = null;
  }

  void acknowledgeGap() => hasGap = false;

  bool _isStale(EcgBatch batch) {
    final last = lastMeasuredAt;
    if (last == null) return false;
    return batch.measuredAt.isBefore(last.subtract(const Duration(seconds: 2)));
  }

  void _detectGap(EcgBatch batch) {
    final last = lastMeasuredAt;
    if (last == null) return;

    final rate = batch.sampleRate > 0 ? batch.sampleRate : (sampleRate ?? 250);
    final expectedMs = batch.samples.length * 1000 / rate;
    final deltaMs = batch.measuredAt.difference(last).inMilliseconds;
    if (deltaMs > expectedMs * 2.5) hasGap = true;
  }
}
