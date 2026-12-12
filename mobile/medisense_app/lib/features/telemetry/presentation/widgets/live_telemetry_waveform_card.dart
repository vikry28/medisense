import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import 'live_waveform_chart.dart';

class LiveTelemetryWaveformCard extends StatelessWidget {
  const LiveTelemetryWaveformCard({
    super.key,
    required this.samples,
    required this.bpm,
  });

  final List<int> samples;
  final int bpm;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground(brightness),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.cardBorder(brightness)),
          boxShadow: isDark
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0F172A14),
                    blurRadius: 30,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LiveWaveformChart(samples: samples, bpm: bpm),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(child: _TimelineLabel('-30 dtk', TextAlign.left)),
                  Expanded(child: _TimelineLabel('-20 dtk')),
                  Expanded(child: _TimelineLabel('-10 dtk')),
                  Expanded(child: _TimelineLabel('-5 dtk')),
                  Expanded(
                    child: Text(
                      '0 dtk (Live)',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.badge.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF005CAB),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Color(0xFF005CAB),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Grafik menampilkan kalkulasi gelombang fotopletismografi '
                      '(PPG IR Peak MAX30102) secara kontinyu, bukan sadapan '
                      'EKG elektroda medis.',
                      style: context.typography.cardSubtitle.copyWith(
                        fontSize: 10,
                        height: 1.25,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineLabel extends StatelessWidget {
  const _TimelineLabel(this.text, [this.align = TextAlign.center]);

  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.typography.meta.copyWith(
        fontSize: 9,
        color: const Color(0xFF8C98A6),
      ),
    );
  }
}
