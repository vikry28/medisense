import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/service/medisense_ai_service.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../ai/presentation/widgets/ai_insight_card.dart';

class SmartAlertTriageCard extends StatefulWidget {
  const SmartAlertTriageCard({super.key, required this.alert});

  final AlertModel alert;

  @override
  State<SmartAlertTriageCard> createState() => _SmartAlertTriageCardState();
}

class _SmartAlertTriageCardState extends State<SmartAlertTriageCard> {
  String? _explanation;
  String? _error;
  bool _loading = false;
  int _requestId = 0;

  @override
  void didUpdateWidget(covariant SmartAlertTriageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.alert.id != widget.alert.id ||
        oldWidget.alert.parameter != widget.alert.parameter) {
      _requestId++;
      _explanation = null;
      _error = null;
      _loading = false;
    }
  }

  Future<void> _explain() async {
    if (_loading) return;
    final int requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final String result = await getIt<MediSenseAiService>().explainAlert(
        widget.alert,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _explanation = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = describeError(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AiInsightCard(
      title: 'Triase Peringatan AI',
      subtitle:
          'Penjelasan & langkah awal untuk: ${widget.alert.parameter.label}',
      icon: Icons.medical_information_outlined,
      accentColor: const Color(0xFFB45309),
      content: _explanation,
      isLoading: _loading,
      errorMessage: _error,
      primaryActionLabel: _explanation == null ? 'Analisis' : 'Ulangi',
      onPrimaryAction: _explain,
    );
  }
}
