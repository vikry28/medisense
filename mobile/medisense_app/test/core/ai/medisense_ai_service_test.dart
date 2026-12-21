import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/service/medisense_ai_service.dart';
import 'package:medisense_app/core/models/measurement.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/widgets/app_header.dart';
import 'package:medisense_app/features/ai/presentation/pages/ai_assistant_page.dart';

void main() {
  final GetIt sl = GetIt.instance;

  tearDown(() async {
    await sl.reset();
  });

  test(
    'MediSenseAiService builds vitals summary and question prompts',
    () async {
      String? capturedPrompt;
      final MediSenseAiService service = MediSenseAiService(
        generateText: (String prompt) async {
          capturedPrompt = prompt;
          return 'Ringkasan vitals: kondisi stabil.';
        },
      );

      final DateTime now = DateTime(2026, 12, 13);
      final String summary = await service.summarizeVitals(
        latest: Measurement(
          id: 'm1',
          deviceId: 'd1',
          messageId: 'msg-1',
          heartRate: 76,
          spo2: 98,
          temperature: 36.7,
          signalQuality: SignalQuality.good,
          measuredAt: now,
          receivedAt: now,
        ),
        unreadAlerts: 2,
      );

      expect(summary, 'Ringkasan vitals: kondisi stabil.');
      expect(capturedPrompt, contains('76 BPM'));
      expect(capturedPrompt, contains('98%'));
      expect(capturedPrompt, contains('36.7'));
    },
  );

  testWidgets(
    'AiAssistantPage renders AppHeader, quick chips, and AI response',
    (WidgetTester tester) async {
      await sl.reset();
      sl.registerLazySingleton<MediSenseAiService>(
        () => MediSenseAiService(
          generateText: (_) async =>
              'Detak jantung Anda berada dalam rentang normal.',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light(), home: const AiAssistantPage()),
      );

      expect(find.byType(AppHeader), findsOneWidget);
      expect(find.text('Asisten Kesehatan AI'), findsOneWidget);
      expect(find.text('Ringkas kondisi saya'), findsOneWidget);

      await tester.tap(find.text('Ringkas kondisi saya'));
      await tester.pumpAndSettle();

      expect(
        find.text('Detak jantung Anda berada dalam rentang normal.'),
        findsOneWidget,
      );
    },
  );
}
