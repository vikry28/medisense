import 'package:flutter_test/flutter_test.dart';
import 'package:medisense_app/core/utils/formatters.dart';

void main() {
  test('formatMetric handles null and rounding', () {
    expect(formatMetric(null), '--');
    expect(formatMetric(72.44, decimals: 0), '72');
    expect(formatMetric(97.2, decimals: 1, suffix: '%'), '97.2 %');
  });

  test('formatDurationLabel switches from seconds to minutes', () {
    expect(formatDurationLabel(const Duration(seconds: 45)), '45s');
    expect(formatDurationLabel(const Duration(minutes: 2)), '2m');
  });

  test('relativeTime uses friendly buckets', () {
    final DateTime now = DateTime.utc(2026, 1, 1, 12);

    expect(
      relativeTime(now.subtract(const Duration(seconds: 10)), now: now),
      'just now',
    );
    expect(
      relativeTime(now.subtract(const Duration(minutes: 5)), now: now),
      '5 min ago',
    );
    expect(
      relativeTime(now.subtract(const Duration(hours: 3)), now: now),
      '3 h ago',
    );
    expect(
      relativeTime(now.subtract(const Duration(days: 1)), now: now),
      'yesterday',
    );
    expect(
      relativeTime(now.subtract(const Duration(days: 3)), now: now),
      '3 days ago',
    );
  });
}
