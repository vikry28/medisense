/// One selectable capsule in the history chart.
class HistoryChartPoint {
  const HistoryChartPoint({
    required this.day,
    required this.month,
    required this.height,
    required this.bottom,
    this.primary,
    this.secondary,
  });

  final String day;
  final String month;

  /// Fraction of the chart canvas occupied by the capsule.
  final double height;

  /// Distance of the capsule from the canvas baseline, as a fraction.
  final double bottom;

  final String? primary;
  final String? secondary;
}

/// Style of the small illustration badge on a measurement card.
enum HistoryMeasurementIcon { clock, pulse, heart }

/// A measurement card rendered in the history timeline.
class HistoryMeasurementEntry {
  const HistoryMeasurementEntry({
    required this.time,
    required this.value,
    required this.bpm,
    required this.status,
    required this.meta,
    required this.icon,
    this.statusTone = HistoryStatusTone.positive,
  });

  final String time;
  final String value;
  final String bpm;
  final String status;
  final String meta;
  final HistoryMeasurementIcon icon;
  final HistoryStatusTone statusTone;
}

enum HistoryStatusTone { positive, info }

/// Reference values from the supplied history HTML.
///
/// They are used as a visual placeholder while the cubit has not produced
/// readings yet, so the screen keeps the intended layout instead of collapsing
/// into an empty box during the first frame.
class HistorySampleData {
  const HistorySampleData._();

  static const List<HistoryChartPoint> chartPoints = <HistoryChartPoint>[
    HistoryChartPoint(
      day: '24',
      month: '10',
      height: 0.58,
      bottom: 0.18,
      primary: '118',
      secondary: '78',
    ),
    HistoryChartPoint(
      day: '25',
      month: '10',
      height: 0.68,
      bottom: 0.26,
      primary: '125',
      secondary: '79',
    ),
    HistoryChartPoint(
      day: '26',
      month: '10',
      height: 0.65,
      bottom: 0.13,
      primary: '133',
      secondary: '80',
    ),
    HistoryChartPoint(
      day: '27',
      month: '10',
      height: 0.45,
      bottom: 0.22,
      primary: '112',
      secondary: '76',
    ),
    HistoryChartPoint(
      day: '28',
      month: '10',
      height: 0.62,
      bottom: 0.27,
      primary: '128',
      secondary: '81',
    ),
    HistoryChartPoint(
      day: '29',
      month: '10',
      height: 0.55,
      bottom: 0.23,
      primary: '120',
      secondary: '77',
    ),
  ];

  static const List<HistoryMeasurementEntry> measurements =
      <HistoryMeasurementEntry>[
        HistoryMeasurementEntry(
          time: '07:30',
          value: '112/64',
          bpm: '80',
          status: 'Optimal Range',
          meta: 'MediSense Smart Cuff v2',
          icon: HistoryMeasurementIcon.clock,
        ),
        HistoryMeasurementEntry(
          time: '12:15',
          value: '120/78',
          bpm: '74',
          status: 'Normal Rest',
          meta: 'SpO2: 99%',
          icon: HistoryMeasurementIcon.pulse,
          statusTone: HistoryStatusTone.info,
        ),
        HistoryMeasurementEntry(
          time: '19:40',
          value: '118/75',
          bpm: '76',
          status: 'Post Evening Walk',
          meta: 'SpO2: 98%',
          icon: HistoryMeasurementIcon.heart,
        ),
      ];

  static const String dateLabel = '29 OCTOBER 2021';
  static const String countLabel = '300 measurements taken';
}
