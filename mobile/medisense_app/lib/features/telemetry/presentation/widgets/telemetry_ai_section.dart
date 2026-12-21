import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/service/medisense_ai_service.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../ai/presentation/widgets/ai_insight_card.dart';

class TelemetryAiSection extends StatefulWidget {
  const TelemetryAiSection({super.key, required this.measurement});

  final Measurement? measurement;

  @override
  State<TelemetryAiSection> createState() => _TelemetryAiSectionState();
}

class _TelemetryAiSectionState extends State<TelemetryAiSection> {
  String? _trendAnalysis;
  String? _trendError;
  bool _loadingTrend = false;

  String? _doctorReport;
  String? _reportError;
  bool _loadingReport = false;

  Future<void> _analyzeTrend() async {
    if (_loadingTrend) return;
    setState(() {
      _loadingTrend = true;
      _trendError = null;
    });
    try {
      final String result = await getIt<MediSenseAiService>()
          .analyzeTelemetryTrend(
            series: const <SeriesPoint>[],
            latest: widget.measurement,
            rangeLabel: 'sesi telemetri aktif',
          );
      if (!mounted) return;
      setState(() => _trendAnalysis = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _trendError = describeError(e));
    } finally {
      if (mounted) {
        setState(() => _loadingTrend = false);
      }
    }
  }

  Future<void> _generateReport() async {
    if (_loadingReport) return;
    setState(() {
      _loadingReport = true;
      _reportError = null;
    });
    try {
      final String result = await getIt<MediSenseAiService>()
          .generateDoctorReport(latest: widget.measurement);
      if (!mounted) return;
      setState(() => _doctorReport = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _reportError = describeError(e));
    } finally {
      if (mounted) {
        setState(() => _loadingReport = false);
      }
    }
  }

  Future<void> _copyReport() async {
    final String? text = _doctorReport;
    if (text == null || text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ringkasan konsultasi disalin ke clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AiInsightCard(
          title: 'Analisis Tren Grafik',
          subtitle: 'Ringkasan 1-klik pola telemetri saat ini',
          icon: Icons.show_chart_rounded,
          accentColor: const Color(0xFF005CAB),
          content: _trendAnalysis,
          isLoading: _loadingTrend,
          errorMessage: _trendError,
          primaryActionLabel: _trendAnalysis == null
              ? 'Analisis Tren'
              : 'Ulangi',
          onPrimaryAction: _analyzeTrend,
        ),
        const SizedBox(height: 12),
        AiInsightCard(
          title: 'Ringkasan Konsultasi Dokter',
          subtitle: 'Format siap baca & salin untuk kontrol medis',
          icon: Icons.description_outlined,
          accentColor: const Color(0xFF0F8C7B),
          content: _doctorReport,
          isLoading: _loadingReport,
          errorMessage: _reportError,
          primaryActionLabel: _doctorReport == null
              ? 'Buat Laporan'
              : 'Perbarui',
          onPrimaryAction: _generateReport,
          secondaryActionLabel: _doctorReport != null ? 'Salin Laporan' : null,
          onSecondaryAction: _doctorReport != null ? _copyReport : null,
        ),
      ],
    );
  }
}
