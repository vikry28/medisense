import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/widgets/vital_metric_card.dart';

class LiveTelemetryVitalsSection extends StatelessWidget {
  const LiveTelemetryVitalsSection({
    super.key,
    required this.measurement,
    this.onHeartRateDetail,
    this.onSpo2Detail,
    this.onTemperatureDetail,
  });

  final Measurement? measurement;
  final VoidCallback? onHeartRateDetail;
  final VoidCallback? onSpo2Detail;
  final VoidCallback? onTemperatureDetail;

  @override
  Widget build(BuildContext context) {
    final int heartRate = measurement?.heartRate ?? 78;
    final int spo2 = measurement?.spo2 ?? 98;
    final double temperature = measurement?.temperature ?? 36.7;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: VitalMetricCard(
                  icon: Icons.favorite,
                  iconColor: const Color(0xFFF43F5E),
                  iconBackgroundColor: const Color(0xFFFFF1F2),
                  iconRingColor: const Color(0x80FFE4E6),
                  statusLabel: heartRate >= 60 && heartRate <= 100
                      ? 'Normal (60-100)'
                      : 'Perlu Perhatian',
                  statusColor: const Color(0xFF047857),
                  statusBackgroundColor: const Color(0xFFECFDF5),
                  label: 'Denyut Jantung',
                  value: '$heartRate',
                  unit: 'BPM',
                  trendIcon: Icons.trending_up,
                  trendText: '+1 bpm (MAX30102 IR Peak)',
                  trendColor: const Color(0xFF059669),
                  timeLabel: 'Live Stream',
                  detailTooltip: 'Detail Denyut Jantung',
                  onDetail: onHeartRateDetail,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: VitalMetricCard(
                  icon: Icons.water_drop,
                  iconColor: const Color(0xFF0D9488),
                  iconBackgroundColor: const Color(0xFFF0FDFA),
                  iconRingColor: const Color(0x80CCFBF1),
                  statusLabel: spo2 >= 95 ? 'Optimal' : 'Perlu Perhatian',
                  statusColor: const Color(0xFF0F766E),
                  statusBackgroundColor: const Color(0xFFF0FDFA),
                  label: 'Saturasi Oksigen',
                  value: '$spo2',
                  unit: '% SpO2',
                  trendIcon: Icons.check_circle,
                  trendText: 'Stabil (R-Ratio: 0.81)',
                  trendColor: const Color(0xFF0D9488),
                  timeLabel: 'Live Stream',
                  detailTooltip: 'Detail Saturasi Oksigen',
                  onDetail: onSpo2Detail,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          VitalMetricCard(
            layout: VitalMetricCardLayout.horizontal,
            borderRadius: 16,
            icon: Icons.device_thermostat,
            iconColor: const Color(0xFFD97706),
            iconBackgroundColor: const Color(0xFFFFFBEB),
            iconRingColor: const Color(0x80FEF3C7),
            statusLabel: temperature >= 36.1 && temperature <= 37.2
                ? 'Afebrile (Normal)'
                : 'Perlu Perhatian',
            statusColor: const Color(0xFF047857),
            statusBackgroundColor: const Color(0xFFECFDF5),
            label: 'Suhu Tubuh',
            value: temperature.toStringAsFixed(1),
            unit: '°C',
            trendIcon: Icons.arrow_forward,
            trendText: 'Sensor NTC Stabil (±0.05°C)',
            trendColor: const Color(0xFF059669),
            timeLabel: 'Real-time',
            detailTooltip: 'Detail Suhu Tubuh',
            onDetail: onTemperatureDetail,
          ),
        ],
      ),
    );
  }
}
