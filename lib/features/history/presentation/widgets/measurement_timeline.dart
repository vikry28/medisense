import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import 'history_view_data.dart';

/// Timeline header and stacked measurement cards from the history design.
class MeasurementTimeline extends StatelessWidget {
  const MeasurementTimeline({
    super.key,
    required this.entries,
    required this.dateLabel,
    required this.countLabel,
  });

  final List<HistoryMeasurementEntry> entries;
  final String dateLabel;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'MEASUREMENT LIST',
          style: context.typography.badge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: const Color(0xFF102A43),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          countLabel,
          style: context.typography.cardSubtitle.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Stack(
            children: <Widget>[
              Positioned(
                left: -19,
                top: 14,
                bottom: 0,
                width: 2,
                child: Container(color: const Color(0x402878D0)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2878D0),
                          shape: BoxShape.circle,
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x3387B4F5),
                              blurRadius: 0,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          dateLabel,
                          style: context.typography.badge.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: const Color(0xFF102A43),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < entries.length; i++) ...<Widget>[
                    MeasurementTimelineCard(entry: entries[i]),
                    if (i != entries.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One white measurement card with values and a supplementary status row.
class MeasurementTimelineCard extends StatelessWidget {
  const MeasurementTimelineCard({super.key, required this.entry});

  final HistoryMeasurementEntry entry;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: isDark
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        entry.time,
                        style: context.typography.cardSubtitle.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        entry.value,
                        style: context.typography.metricValue.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          color: const Color(0xFF0C2340),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            entry.bpm,
                            style: context.typography.metricValue.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0284C7),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'BPM',
                            style: context.typography.meta.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _MeasurementIconBadge(icon: entry.icon),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              _StatusPill(label: entry.status, tone: entry.statusTone),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.meta,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typography.meta.copyWith(
                    fontSize: 11,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeasurementIconBadge extends StatelessWidget {
  const _MeasurementIconBadge({required this.icon});

  final HistoryMeasurementIcon icon;

  @override
  Widget build(BuildContext context) {
    switch (icon) {
      case HistoryMeasurementIcon.clock:
        return Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: <Color>[Color(0xFF1E293B), Color(0xFF38BDF8)],
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.schedule,
              size: 20,
              color: Color(0xFF0369A1),
            ),
          ),
        );
      case HistoryMeasurementIcon.pulse:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCCFBF1)),
          ),
          child: const Icon(
            Icons.monitor_heart_outlined,
            size: 20,
            color: Color(0xFF18A999),
          ),
        );
      case HistoryMeasurementIcon.heart:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFECDD3)),
          ),
          child: const Icon(
            Icons.favorite_border_rounded,
            size: 20,
            color: Color(0xFFF43F5E),
          ),
        );
    }
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.tone});

  final String label;
  final HistoryStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final bool positive = tone == HistoryStatusTone.positive;
    final Color background = positive
        ? const Color(0xFFECFDF5)
        : const Color(0xFFEFF6FF);
    final Color foreground = positive
        ? const Color(0xFF047857)
        : const Color(0xFF1D4ED8);
    final Color dot = positive
        ? const Color(0xFF10B981)
        : const Color(0xFF3B82F6);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: context.typography.badge.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
