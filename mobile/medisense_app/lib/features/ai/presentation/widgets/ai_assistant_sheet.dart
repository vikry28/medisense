import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/service/medisense_ai_service.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/models/device.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../../core/ui/widgets/app_text_field.dart';

Future<void> showAiAssistantSheet(
  BuildContext context, {
  Measurement? latest,
  Device? device,
  List<SeriesPoint> series = const <SeriesPoint>[],
  int unreadAlerts = 0,
  AlertModel? initialAlert,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return _AiAssistantSheet(
        latest: latest,
        device: device,
        series: series,
        unreadAlerts: unreadAlerts,
        initialAlert: initialAlert,
      );
    },
  );
}

class _AiAssistantSheet extends StatefulWidget {
  const _AiAssistantSheet({
    this.latest,
    this.device,
    this.series = const <SeriesPoint>[],
    this.unreadAlerts = 0,
    this.initialAlert,
  });

  final Measurement? latest;
  final Device? device;
  final List<SeriesPoint> series;
  final int unreadAlerts;
  final AlertModel? initialAlert;

  @override
  State<_AiAssistantSheet> createState() => _AiAssistantSheetState();
}

class _AiAssistantSheetState extends State<_AiAssistantSheet> {
  final TextEditingController _questionController = TextEditingController();
  bool _loading = false;
  String? _response;
  String? _error;

  @override
  void initState() {
    super.initState();
    final AlertModel? alert = widget.initialAlert;
    if (alert != null) {
      _explainAlert(alert, duringInit: true);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  MediSenseAiService get _ai => getIt<MediSenseAiService>();

  Future<void> _runTask(
    Future<String> Function() task, {
    bool duringInit = false,
  }) async {
    if (!duringInit && _loading) return;
    if (duringInit) {
      _loading = true;
      _error = null;
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final String result = await task();
      if (!mounted) return;
      setState(() {
        _response = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = describeError(
          e,
          fallback: 'AI tidak dapat menjawab saat ini. Coba lagi.',
        );
        _loading = false;
      });
    }
  }

  Future<void> _explainAlert(AlertModel alert, {bool duringInit = false}) =>
      _runTask(() => _ai.explainAlert(alert), duringInit: duringInit);

  Future<void> _summarize() => _runTask(
    () => _ai.summarizeVitals(
      latest: widget.latest,
      series: widget.series,
      unreadAlerts: widget.unreadAlerts,
    ),
  );

  Future<void> _ask([String? preset]) {
    if (_loading) return Future<void>.value();
    final String question = (preset ?? _questionController.text).trim();
    if (question.isEmpty) return Future<void>.value();
    if (preset == null) _questionController.clear();
    FocusScope.of(context).unfocus();
    return _runTask(
      () => _ai.askAssistant(
        question: question,
        latest: widget.latest,
        device: widget.device,
        unreadAlerts: widget.unreadAlerts,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF005CAB).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF005CAB),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Asisten Kesehatan AI',
                          style: context.typography.sectionTitle,
                        ),
                        Text(
                          'Didukung Firebase AI (Gemini)',
                          style: context.typography.cardSubtitle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ActionChip(
                    label: const Text('Ringkas kondisi saya'),
                    onPressed: _loading ? null : _summarize,
                  ),
                  ActionChip(
                    label: const Text('Apakah detak jantung normal?'),
                    onPressed: _loading
                        ? null
                        : () => _ask(
                            'Apakah detak jantung saya saat ini normal?',
                          ),
                  ),
                  ActionChip(
                    label: const Text('Tips menjaga SpO2'),
                    onPressed: _loading
                        ? null
                        : () => _ask(
                            'Bagaimana cara menjaga saturasi oksigen tetap optimal?',
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_loading)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(brightness),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Menganalisis data vital Anda…'),
                    ],
                  ),
                )
              else if (_error != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _error!,
                    style: context.typography.cardSubtitle.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                )
              else if (_response != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(brightness),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder(brightness)),
                  ),
                  child: SelectableText(
                    _response!,
                    style: context.typography.cardSubtitle.copyWith(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.primaryText(brightness),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: _questionController,
                      hint: 'Tanyakan tentang kondisi vital Anda…',
                      prefixIcon: Icons.chat_bubble_outline_rounded,
                      enabled: !_loading,
                      textInputAction: TextInputAction.send,
                      onFieldSubmitted: (_) => _ask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: FilledButton(
                      onPressed: _loading ? null : () => _ask(),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(Icons.send_rounded, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
