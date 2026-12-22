import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/history_cubit.dart';
import 'history_filter_card.dart';
import 'history_filter_sheet.dart';
import 'history_view_data.dart';
import 'measurement_timeline.dart';
import 'trend_chart.dart';

class TrendTab extends StatelessWidget {
  const TrendTab({super.key});

  static final DateFormat _timelineDate = DateFormat('dd MMMM yyyy');

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (BuildContext context, HistoryState state) {
        final List<HistoryChartPoint> chartPoints = _chartPoints(state);
        final List<HistoryMeasurementEntry> entries = _measurementEntries(
          state,
        );
        final String dateLabel = state.recent.isEmpty
            ? HistorySampleData.dateLabel
            : _timelineDate
                  .format(state.recent.first.measuredAt.toLocal())
                  .toUpperCase();

        return RefreshIndicator(
          onRefresh: () => context.read<HistoryCubit>().refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: <Widget>[
              HistoryFilterCard(onTap: () => _openFilterSheet(context, state)),
              if (state.isLoading) ...<Widget>[
                const SizedBox(height: 10),
                const SizedBox(
                  height: 2,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              ],
              const SizedBox(height: 24),
              if (state.error != null) ...<Widget>[
                ErrorBanner(
                  message: state.error!,
                  onRetry: () => context.read<HistoryCubit>().refresh(),
                ),
                const SizedBox(height: 16),
              ],
              TrendChart(points: chartPoints, initialSelectedIndex: 2),
              const SizedBox(height: 32),
              MeasurementTimeline(
                entries: entries,
                dateLabel: dateLabel,
                countLabel: state.total > 0
                    ? '${state.total} measurements taken'
                    : HistorySampleData.countLabel,
              ),
            ],
          ),
        );
      },
    );
  }

  List<HistoryChartPoint> _chartPoints(HistoryState state) {
    final List<SeriesPoint> recentSeries = state.series.length <= 6
        ? state.series
        : state.series.sublist(state.series.length - 6);
    if (recentSeries.isEmpty) return HistorySampleData.chartPoints;

    final List<double> values = <double>[
      for (final SeriesPoint point in recentSeries)
        state.parameter.seriesValueOf(point) ?? 0,
    ];
    final double min = values.reduce((double a, double b) => a < b ? a : b);
    final double max = values.reduce((double a, double b) => a > b ? a : b);
    final double range = max - min == 0 ? 1 : max - min;
    final int decimals = state.parameter.decimals;

    return <HistoryChartPoint>[
      for (int i = 0; i < recentSeries.length; i++)
        HistoryChartPoint(
          day: recentSeries[i].bucket.day.toString().padLeft(2, '0'),
          month: recentSeries[i].bucket.month.toString().padLeft(2, '0'),
          height: 0.35 + 0.5 * ((values[i] - min) / range),
          bottom: 0.12 + 0.18 * (1 - ((values[i] - min) / range)),
          primary: formatMetric(values[i], decimals: decimals),
          secondary: formatMetric(
            state.parameter == MeasurementParameter.heartRate
                ? recentSeries[i].spo2
                : recentSeries[i].heartRate,
            decimals: 0,
          ),
        ),
    ];
  }

  List<HistoryMeasurementEntry> _measurementEntries(HistoryState state) {
    if (state.recent.isEmpty) return HistorySampleData.measurements;

    return <HistoryMeasurementEntry>[
      for (int i = 0; i < state.recent.length && i < 3; i++)
        HistoryMeasurementEntry(
          time: formatClock(state.recent[i].measuredAt),
          value: formatInt(state.recent[i].heartRate),
          bpm: formatInt(state.recent[i].heartRate),
          status: switch (state.recent[i].signalQuality) {
            SignalQuality.good => 'Optimal Range',
            SignalQuality.fair => 'Normal Rest',
            SignalQuality.poor => 'Perlu Perhatian',
          },
          meta: state.recent[i].spo2 == null
              ? 'MediSense Smart Cuff v2'
              : 'SpO2: ${state.recent[i].spo2}%',
          icon: switch (i) {
            0 => HistoryMeasurementIcon.clock,
            1 => HistoryMeasurementIcon.pulse,
            _ => HistoryMeasurementIcon.heart,
          },
          statusTone: state.recent[i].signalQuality == SignalQuality.fair
              ? HistoryStatusTone.info
              : HistoryStatusTone.positive,
        ),
    ];
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    HistoryState state,
  ) async {
    final HistoryCubit cubit = context.read<HistoryCubit>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return HistoryFilterSheet(
          state: state,
          onApply:
              (
                DateTime from,
                DateTime to,
                MeasurementParameter parameter,
                HistoryRange? preset,
              ) {
                if (preset != null) {
                  cubit.applyPresetFilter(parameter: parameter, range: preset);
                } else {
                  cubit.applyFilter(parameter: parameter, from: from, to: to);
                }
              },
        );
      },
    );
  }
}
