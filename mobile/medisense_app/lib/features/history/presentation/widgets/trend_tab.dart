import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../cubit/history_cubit.dart';
import 'trend_chart.dart';

class TrendTab extends StatelessWidget {
  const TrendTab({super.key});

  int _decimals(MeasurementParameter parameter) =>
      parameter == MeasurementParameter.temperature ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (BuildContext context, HistoryState state) {
        final ThemeData theme = Theme.of(context);
        final MeasurementParameter parameter = state.parameter;

        return RefreshIndicator(
          onRefresh: () => context.read<HistoryCubit>().refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: <Widget>[
              _RangeSelector(
                selected: state.range,
                onSelected: (HistoryRange range) =>
                    context.read<HistoryCubit>().setRange(range),
              ),
              const SizedBox(height: 8),
              _ParameterSelector(
                selected: parameter,
                onSelected: (MeasurementParameter value) =>
                    context.read<HistoryCubit>().setParameter(value),
              ),
              const SizedBox(height: 16),
              if (state.error != null) ...<Widget>[
                ErrorBanner(
                  message: state.error!,
                  onRetry: () => context.read<HistoryCubit>().refresh(),
                ),
                const SizedBox(height: 12),
              ],
              _StatsCard(state: state),
              const SizedBox(height: 12),
              SectionCard(
                title: '${parameter.label} trend',
                subtitle:
                    '${state.range.label} · ${state.range.bucket} buckets · ${state.series.length} points',
                trailing: state.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                child: SizedBox(height: 220, child: _chartBody(context, state)),
              ),
              const SizedBox(height: 16),
              Text('Recent readings', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Newest ${state.recent.length} readings in the selected range.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              _RecentReadings(
                recent: state.recent,
                parameter: parameter,
                decimals: _decimals(parameter),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chartBody(BuildContext context, HistoryState state) {
    if (state.isLoading && state.series.isEmpty) {
      return const LoadingView(message: 'Loading trend…', compact: true);
    }
    if (state.isEmpty) {
      return const EmptyState(
        compact: true,
        icon: Icons.show_chart,
        title: 'No readings in this period',
        message: 'Try a longer range or wait for the sensor to report again.',
      );
    }
    return TrendChart(
      series: state.series,
      parameter: state.parameter,
      range: state.range,
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.selected, required this.onSelected});

  final HistoryRange selected;
  final ValueChanged<HistoryRange> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final HistoryRange range in HistoryRange.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(range.label),
                selected: range == selected,
                onSelected: (_) => onSelected(range),
              ),
            ),
        ],
      ),
    );
  }
}

class _ParameterSelector extends StatelessWidget {
  const _ParameterSelector({required this.selected, required this.onSelected});

  final MeasurementParameter selected;
  final ValueChanged<MeasurementParameter> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final MeasurementParameter parameter
              in MeasurementParameter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  parameter.icon,
                  size: 16,
                  color: parameter == selected
                      ? AppColors.adaptive(theme.brightness, parameter.color)
                      : theme.colorScheme.onSurfaceVariant,
                ),
                label: Text(parameter.shortLabel),
                selected: parameter == selected,
                selectedColor: AppColors.adaptive(
                  theme.brightness,
                  parameter.color,
                ).withValues(alpha: 0.14),
                onSelected: (_) => onSelected(parameter),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.state});

  final HistoryState state;

  @override
  Widget build(BuildContext context) {
    final int decimals = state.parameter == MeasurementParameter.temperature
        ? 1
        : 0;
    final SeriesStats stats = state.stats;

    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: <Widget>[
          _StatCell(
            label: 'Minimum',
            value: stats.hasData
                ? formatMetric(stats.min, decimals: decimals)
                : '--',
            unit: stats.hasData ? state.parameter.unit : null,
          ),
          const _StatDivider(),
          _StatCell(
            label: 'Average',
            value: stats.hasData
                ? formatMetric(stats.average, decimals: decimals)
                : '--',
            unit: stats.hasData ? state.parameter.unit : null,
            emphasised: true,
          ),
          const _StatDivider(),
          _StatCell(
            label: 'Maximum',
            value: stats.hasData
                ? formatMetric(stats.max, decimals: decimals)
                : '--',
            unit: stats.hasData ? state.parameter.unit : null,
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.unit,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final String? unit;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: emphasised ? theme.colorScheme.primary : null,
                  ),
                ),
                if (unit != null) ...<Widget>[
                  const SizedBox(width: 3),
                  Text(
                    unit!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _RecentReadings extends StatelessWidget {
  const _RecentReadings({
    required this.recent,
    required this.parameter,
    required this.decimals,
  });

  final List<Measurement> recent;
  final MeasurementParameter parameter;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    if (recent.isEmpty) {
      return const SectionCard(
        child: EmptyState(
          compact: true,
          icon: Icons.inbox_outlined,
          title: 'No recent readings',
          message: 'Readings appear here as soon as the sensor reports them.',
        ),
      );
    }

    final ThemeData theme = Theme.of(context);

    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < recent.length; i++) ...<Widget>[
            _ReadingRow(
              measurement: recent[i],
              parameter: parameter,
              decimals: decimals,
            ),
            if (i != recent.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({
    required this.measurement,
    required this.parameter,
    required this.decimals,
  });

  final Measurement measurement;
  final MeasurementParameter parameter;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double? value = parameter.valueOf(measurement);
    final Color accent = AppColors.adaptive(theme.brightness, parameter.color);

    final (
      StatusTone tone,
      String quality,
    ) = switch (measurement.signalQuality) {
      SignalQuality.good => (StatusTone.positive, 'Good'),
      SignalQuality.fair => (StatusTone.warning, 'Fair'),
      SignalQuality.poor => (StatusTone.negative, 'Poor'),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(parameter.icon, size: 18, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  value == null
                      ? '--'
                      : '${formatMetric(value, decimals: decimals)} ${parameter.unit}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  formatDateTime(measurement.measuredAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          StatusPill(label: quality, tone: tone, dense: true),
        ],
      ),
    );
  }
}
