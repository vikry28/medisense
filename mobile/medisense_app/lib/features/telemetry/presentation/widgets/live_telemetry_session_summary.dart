import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

class LiveTelemetrySessionSummary extends StatelessWidget {
  const LiveTelemetrySessionSummary({
    super.key,
    required this.duration,
    required this.packetCount,
    this.batteryPercent = 88,
  });

  static final NumberFormat _packets = NumberFormat.decimalPattern('en_US');

  final Duration duration;
  final int packetCount;
  final int batteryPercent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0F172A14),
              blurRadius: 30,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _SummaryItem(
                label: 'Durasi Sesi',
                value: _formatDuration(duration),
              ),
            ),
            const _Divider(),
            Expanded(
              child: _SummaryItem(
                label: 'Paket Data',
                value: '${_packets.format(packetCount)} pts',
              ),
            ),
            const _Divider(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Label('Baterai ESP32'),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.battery_charging_full,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$batteryPercent%',
                        style: context.typography.sectionAction.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDuration(Duration value) {
    final String hours = value.inHours.toString().padLeft(2, '0');
    final String minutes = (value.inMinutes % 60).toString().padLeft(2, '0');
    final String seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.typography.meta.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8C98A6),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Label(label),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.typography.sectionAction.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: const Color(0xFFF1F5F9),
    );
  }
}
