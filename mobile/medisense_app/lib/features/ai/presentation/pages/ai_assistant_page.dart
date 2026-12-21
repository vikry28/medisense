import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/models/alert.dart';
import '../../../../core/models/device.dart';
import '../../../../core/models/measurement.dart';
import '../../../../core/service/medisense_ai_service.dart';
import '../../../../core/ui/widgets/app_feedback.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../alerts/presentation/cubit/alerts_cubit.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../widgets/ai_assistant_composer.dart';
import '../widgets/ai_assistant_result_section.dart';
import '../widgets/ai_quick_topics_card.dart';

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({
    super.key,
    this.latest,
    this.device,
    this.series = const <SeriesPoint>[],
    this.unreadAlerts,
    this.initialAlert,
  });

  final Measurement? latest;
  final Device? device;
  final List<SeriesPoint> series;
  final int? unreadAlerts;
  final AlertModel? initialAlert;

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final TextEditingController _questionController = TextEditingController();
  bool _loading = false;
  String? _response;
  String? _error;

  @override
  void initState() {
    super.initState();
    final AlertModel? alert = widget.initialAlert;
    if (alert != null) {
      unawaited(_explainAlert(alert, duringInit: true));
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  MediSenseAiService get _ai => getIt<MediSenseAiService>();

  Device? _resolvedDevice(BuildContext context) {
    if (widget.device != null) return widget.device;
    try {
      return context.read<DevicesCubit>().state.selectedDevice;
    } catch (_) {
      return null;
    }
  }

  int _resolvedUnread(BuildContext context) {
    if (widget.unreadAlerts != null) return widget.unreadAlerts!;
    try {
      return context.read<AlertsCubit>().state.unreadCount;
    } catch (_) {
      return 0;
    }
  }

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
      unreadAlerts: _resolvedUnread(context),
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
        device: _resolvedDevice(context),
        unreadAlerts: _resolvedUnread(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        leading: AppHeaderIconAction(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'Kembali',
          onTap: () => Navigator.of(context).maybePop(),
        ),
        title: 'Asisten Kesehatan AI',
        subtitle: 'Analisa kesehatan anda',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: <Widget>[
                  AiQuickTopicsCard(
                    loading: _loading,
                    onSummarize: () => unawaited(_summarize()),
                    onAsk: (String question) => unawaited(_ask(question)),
                  ),
                  const SizedBox(height: 16),
                  AiAssistantResultSection(
                    loading: _loading,
                    brightness: brightness,
                    error: _error,
                    response: _response,
                  ),
                ],
              ),
            ),
            AiAssistantComposer(
              controller: _questionController,
              loading: _loading,
              onSend: () => unawaited(_ask()),
              brightness: brightness,
            ),
          ],
        ),
      ),
    );
  }
}
