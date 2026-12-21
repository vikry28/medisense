import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/service/medisense_ai_service.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../ai/presentation/widgets/ai_insight_card.dart';

class DashboardAiInsightsSection extends StatefulWidget {
  const DashboardAiInsightsSection({
    super.key,
    required this.latest,
    required this.series,
    required this.unreadAlerts,
  });

  final Measurement? latest;
  final List<SeriesPoint> series;
  final int unreadAlerts;

  @override
  State<DashboardAiInsightsSection> createState() =>
      _DashboardAiInsightsSectionState();
}

class _DashboardAiInsightsSectionState
    extends State<DashboardAiInsightsSection> {
  String? _summary;
  String? _summaryError;
  bool _loadingSummary = false;

  String? _earlyWarning;
  String? _earlyWarningError;
  bool _loadingEarlyWarning = false;

  Future<void> _loadSummary() async {
    if (_loadingSummary) return;
    setState(() {
      _loadingSummary = true;
      _summaryError = null;
    });
    try {
      final String result = await getIt<MediSenseAiService>().summarizeVitals(
        latest: widget.latest,
        series: widget.series,
        unreadAlerts: widget.unreadAlerts,
      );
      if (!mounted) return;
      setState(() {
        _summary = result;
        _loadingSummary = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _summaryError = describeError(e);
        _loadingSummary = false;
      });
    }
  }

  Future<void> _loadEarlyWarning() async {
    if (_loadingEarlyWarning) return;
    setState(() {
      _loadingEarlyWarning = true;
      _earlyWarningError = null;
    });
    try {
      final String result = await getIt<MediSenseAiService>()
          .detectEarlyWarnings(
            latest: widget.latest,
            series: widget.series,
          );
      if (!mounted) return;
      setState(() {
        _earlyWarning = result;
        _loadingEarlyWarning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _earlyWarningError = describeError(e);
        _loadingEarlyWarning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AiInsightCard(
          title: 'Ringkasan Kesehatan AI',
          subtitle: 'Evaluasi harian otomatis dari tanda vital terbaru',
          icon: Icons.auto_awesome_rounded,
          accentColor: const Color(0xFF0F8C7B),
          content: _summary,
          isLoading: _loadingSummary,
          errorMessage: _summaryError,
          primaryActionLabel: _summary == null ? 'Buat Ringkasan' : 'Perbarui',
          onPrimaryAction: _loadSummary,
        ),
        const SizedBox(height: 12),
        AiInsightCard(
          title: 'Deteksi Dini Pola Vital',
          subtitle: 'Pantau tren halus sebelum melewati ambang batas',
          icon: Icons.radar_rounded,
          accentColor: const Color(0xFF005CAB),
          content: _earlyWarning,
          isLoading: _loadingEarlyWarning,
          errorMessage: _earlyWarningError,
          primaryActionLabel: _earlyWarning == null ? 'Cek Pola' : 'Cek Ulang',
          onPrimaryAction: _loadEarlyWarning,
        ),
      ],
    );
  }
}
