import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/ecg.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/error_banner.dart';
import '../../../../core/ui/widgets/info_row.dart';
import '../../../../core/ui/widgets/inline_notice.dart';
import '../../../../core/ui/widgets/loading_view.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../dashboard/presentation/widgets/ecg_waveform.dart';
import '../cubit/ecg_history_cubit.dart';

/// Stored ECG window fetched from `GET /ecg` for the selected preset.
class EcgTab extends StatelessWidget {
  const EcgTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EcgHistoryCubit, EcgHistoryState>(
      builder: (BuildContext context, EcgHistoryState state) {
        final ThemeData theme = Theme.of(context);
        final EcgWindow? window = state.window;

        return RefreshIndicator(
          onRefresh: () => context.read<EcgHistoryCubit>().refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              _PresetSelector(
                selected: state.preset,
                onSelected: (EcgWindowPreset preset) =>
                    context.read<EcgHistoryCubit>().setPreset(preset),
              ),
              const SizedBox(height: 14),
              if (state.error != null) ...<Widget>[
                ErrorBanner(
                  message: state.error!,
                  onRetry: () => context.read<EcgHistoryCubit>().refresh(),
                ),
                const SizedBox(height: 12),
              ],
              _TraceCard(state: state),
              const SizedBox(height: 16),
              if (window != null && window.samples.isNotEmpty) ...<Widget>[
                SectionCard(
                  title: 'Window details',
                  subtitle: 'Raw samples recorded by the sensor',
                  child: Column(
                    children: <Widget>[
                      InfoRow(
                        label: 'Samples',
                        value: '${window.samples.length}',
                        icon: Icons.graphic_eq,
                      ),
                      InfoRow(
                        label: 'Sample rate',
                        value: window.sampleRate == null
                            ? 'Not reported'
                            : '${window.sampleRate} Hz',
                        icon: Icons.speed,
                      ),
                      InfoRow(
                        label: 'Batches',
                        value: '${window.batchCount}',
                        icon: Icons.stacked_line_chart,
                      ),
                      InfoRow(
                        label: 'Resolution',
                        value: window.downsampled
                            ? 'Downsampled for display'
                            : 'Full resolution',
                        icon: Icons.auto_graph,
                      ),
                      InfoRow(
                        label: 'Unit',
                        value: window.unit.toUpperCase(),
                        icon: Icons.straighten,
                      ),
                      InfoRow(
                        label: 'From',
                        value: formatDateTime(window.from),
                        icon: Icons.schedule,
                      ),
                      InfoRow(
                        label: 'To',
                        value: formatDateTime(window.to),
                        icon: Icons.schedule_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'The trace is stored as raw ADC values so no clinical '
                  'interpretation is applied on the phone.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PresetSelector extends StatelessWidget {
  const _PresetSelector({required this.selected, required this.onSelected});

  final EcgWindowPreset selected;
  final ValueChanged<EcgWindowPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final EcgWindowPreset preset in EcgWindowPreset.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(preset.label),
              selected: preset == selected,
              onSelected: (_) => onSelected(preset),
            ),
          ),
        const Spacer(),
        Icon(
          Icons.schedule,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          'Last ${selected.label}',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _TraceCard extends StatelessWidget {
  const _TraceCard({required this.state});

  final EcgHistoryState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final EcgWindow? window = state.window;
    final bool hasSamples = window != null && window.samples.isNotEmpty;

    return SectionCard(
      title: 'ECG trace',
      subtitle: window == null
          ? 'Lead I · ${state.preset.label} window'
          : 'Lead I · ${state.preset.label} window · ${window.batchCount} batches',
      trailing: window?.leadOff == true
          ? const StatusPill(
              label: 'Lead off',
              tone: StatusTone.warning,
              icon: Icons.warning_amber_rounded,
              dense: true,
            )
          : const StatusPill(
              label: 'Lead I',
              tone: StatusTone.info,
              icon: Icons.show_chart,
              dense: true,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (window?.leadOff == true) ...<Widget>[
            const InlineNotice(
              message: 'The electrodes were disconnected during this window. The trace may contain flat segments.',
              tone: NoticeTone.warning,
            ),
            const SizedBox(height: 12),
          ],
          if (state.isLoading && window == null)
            const LoadingView(message: 'Loading ECG trace…', compact: true)
          else if (state.isEmpty)
            const EmptyState(
              compact: true,
              icon: Icons.monitor_heart_outlined,
              title: 'No ECG recorded',
              message: 'No samples were stored for this window. Try a longer preset or wait for the sensor to stream again.',
            )
          else if (hasSamples)
            EcgWaveform(
              samples: window.samples,
              height: 196,
              color: AppColors.adaptive(theme.brightness, AppColors.ecg),
            )
          else
            const EmptyState(
              compact: true,
              icon: Icons.monitor_heart_outlined,
              title: 'No ECG recorded',
              message: 'No samples were stored for this window.',
            ),
          if (hasSamples) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${window.samples.length} samples · '
                    '${window.sampleRate == null ? 'rate unknown' : '${window.sampleRate} Hz'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (state.isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
