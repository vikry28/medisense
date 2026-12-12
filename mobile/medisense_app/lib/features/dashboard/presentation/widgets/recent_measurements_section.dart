import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/utils/formatters.dart';

class RecentMeasurementsSection extends StatelessWidget {
  const RecentMeasurementsSection({
    super.key,
    required this.measurements,
    required this.onViewAll,
    this.deviceCode,
  });

  final List<Measurement> measurements;
  final VoidCallback onViewAll;
  final String? deviceCode;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final List<Measurement> visible = measurements.take(3).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Riwayat Pengukuran Terkini',
                style: context.typography.sectionTitle.copyWith(
                  fontSize: 14,
                  letterSpacing: -0.2,
                ),
              ),
              GestureDetector(
                onTap: onViewAll,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Lihat Semua',
                    style: context.typography.sectionAction.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.adaptive(
                        brightness,
                        const Color(0xFF005CAB),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground(brightness),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder(brightness)),
              ),
              child: Text(
                'Belum ada riwayat pengukuran dari sensor.',
                textAlign: TextAlign.center,
                style: context.typography.cardSubtitle,
              ),
            )
          else
            for (int i = 0; i < visible.length; i++) ...<Widget>[
              _RecentMeasurementTile(
                measurement: visible[i],
                deviceCode: deviceCode,
                onTap: onViewAll,
              ),
              if (i != visible.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _RecentMeasurementTile extends StatelessWidget {
  const _RecentMeasurementTile({
    required this.measurement,
    required this.onTap,
    this.deviceCode,
  });

  final Measurement measurement;
  final String? deviceCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final String bpm = measurement.heartRate?.toString() ?? '--';
    final String spo2 = measurement.spo2?.toString() ?? '--';
    final String temp = measurement.temperature?.toStringAsFixed(1) ?? '--';
    final String code = deviceCode ?? 'ESP32';
    final String timeLabel = relativeTime(measurement.measuredAt);

    final bool abnormal =
        (measurement.heartRate != null &&
            (measurement.heartRate! < 55 || measurement.heartRate! > 100)) ||
        (measurement.spo2 != null && measurement.spo2! < 94) ||
        (measurement.temperature != null && measurement.temperature! > 37.5);

    final Color statusFg = abnormal
        ? AppColors.warning
        : const Color(0xFF059669);
    final Color statusBg = abnormal
        ? const Color(0xFFFFFBEB)
        : const Color(0xFFECFDF5);

    return Material(
      color: AppColors.cardBackground(brightness),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.cardBorder(brightness)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFFF43F5E).withValues(alpha: 0.16)
                      : const Color(0xFFFFF1F2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFFF43F5E).withValues(alpha: 0.3)
                        : const Color(0xFFFFE4E6),
                  ),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  size: 20,
                  color: Color(0xFFF43F5E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Pengukuran Sensor IoT',
                      style: context.typography.cardTitle.copyWith(
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '$bpm BPM • $spo2% SpO2 • $temp°C',
                      style: context.typography.cardSubtitle.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$code • $timeLabel',
                      style: context.typography.meta.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark
                      ? statusFg.withValues(alpha: 0.16)
                      : statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  abnormal ? 'Perhatian' : 'Normal',
                  style: context.typography.badge.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.adaptive(brightness, statusFg),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.secondaryText(brightness),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
