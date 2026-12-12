import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/widgets/vital_metric_card.dart';
import '../../../../core/utils/formatters.dart';

class DashboardVitalsSection extends StatelessWidget {
  const DashboardVitalsSection({
    super.key,
    required this.selectedMetric,
    required this.measurement,
    required this.updatedAt,
  });

  final int selectedMetric;
  final Measurement? measurement;
  final DateTime? updatedAt;

  bool _show(int index) => selectedMetric == 0 || selectedMetric == index;

  @override
  Widget build(BuildContext context) {
    final Measurement? m = measurement;
    final String timeLabel = timeLabelFor(updatedAt ?? m?.measuredAt);
    final Widget hr = VitalMetricCard(
      icon: Icons.favorite,
      iconColor: const Color(0xFFF43F5E),
      iconBackgroundColor: const Color(0xFFFFF1F2),
      iconRingColor: const Color(0x80FFE4E6),
      statusLabel: 'Normal',
      statusColor: const Color(0xFF047857),
      statusBackgroundColor: const Color(0xFFECFDF5),
      label: 'Detak Jantung',
      value: m?.heartRate?.toString() ?? '--',
      unit: 'BPM',
      trendIcon: Icons.trending_up,
      trendText: '+2 bpm (Stabil)',
      trendColor: const Color(0xFF059669),
      timeLabel: timeLabel,
      detailTooltip: 'Detail Detak Jantung',
      onDetail: () => context.go('/history'),
    );
    final Widget spo2 = VitalMetricCard(
      icon: Icons.water_drop,
      iconColor: const Color(0xFF0D9488),
      iconBackgroundColor: const Color(0xFFF0FDFA),
      iconRingColor: const Color(0x80CCFBF1),
      statusLabel: 'Optimal',
      statusColor: const Color(0xFF0F766E),
      statusBackgroundColor: const Color(0xFFF0FDFA),
      label: 'Saturasi SpO2',
      value: m?.spo2?.toString() ?? '--',
      unit: '%',
      trendIcon: Icons.check_circle,
      trendText: 'Sangat Baik',
      trendColor: const Color(0xFF0D9488),
      timeLabel: timeLabel,
      detailTooltip: 'Detail Saturasi Oksigen',
      onDetail: () => context.go('/history'),
    );
    final Widget temp = VitalMetricCard(
      layout: VitalMetricCardLayout.horizontal,
      borderRadius: 16,
      icon: Icons.device_thermostat,
      iconColor: const Color(0xFFD97706),
      iconBackgroundColor: const Color(0xFFFFFBEB),
      iconRingColor: const Color(0x80FEF3C7),
      statusLabel: 'Afebrile / Normal',
      statusColor: const Color(0xFF047857),
      statusBackgroundColor: const Color(0xFFECFDF5),
      label: 'Suhu Tubuh',
      value: m?.temperature?.toStringAsFixed(1) ?? '--',
      unit: '°C',
      trendIcon: Icons.arrow_forward,
      trendText: 'Stabil',
      trendColor: const Color(0xFF059669),
      timeLabel: timeLabel,
      detailTooltip: 'Detail Suhu Tubuh',
      onDetail: () => context.go('/history'),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: <Widget>[
          if (_show(1) && _show(2))
            Row(
              children: <Widget>[
                Expanded(child: hr),
                const SizedBox(width: 14),
                Expanded(child: spo2),
              ],
            )
          else if (_show(1))
            hr
          else if (_show(2))
            spo2,
          if (_show(3)) ...<Widget>[
            if (_show(1) || _show(2)) const SizedBox(height: 12),
            temp,
          ],
        ],
      ),
    );
  }
}
