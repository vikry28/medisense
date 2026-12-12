import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/features/telemetry/presentation/widgets/live_telemetry_body_3d_card.dart';
import 'package:medisense_app/features/telemetry/presentation/widgets/live_telemetry_controls.dart';
import 'package:medisense_app/features/telemetry/presentation/widgets/live_telemetry_session_summary.dart';
import 'package:medisense_app/features/telemetry/presentation/widgets/live_telemetry_vitals_section.dart';
import 'package:medisense_app/features/telemetry/presentation/widgets/live_telemetry_waveform_card.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('waveform card matches the supplied HTML copy', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LiveTelemetryWaveformCard(samples: <int>[], bpm: 78),
    );

    expect(find.text('78 BPM'), findsOneWidget);
    expect(find.text('(Live)'), findsOneWidget);
    for (final String label in <String>[
      '-30 dtk',
      '-20 dtk',
      '-10 dtk',
      '-5 dtk',
      '0 dtk (Live)',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find.text(
        'Grafik menampilkan kalkulasi gelombang fotopletismografi '
        '(PPG IR Peak MAX30102) secara kontinyu, bukan sadapan '
        'EKG elektroda medis.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('vital cards match the supplied HTML values', (
    WidgetTester tester,
  ) async {
    int detailTaps = 0;
    await _pump(
      tester,
      LiveTelemetryVitalsSection(
        measurement: null,
        onHeartRateDetail: () => detailTaps++,
        onSpo2Detail: () {},
        onTemperatureDetail: () {},
      ),
    );

    expect(find.text('Normal (60-100)'), findsOneWidget);
    expect(find.text('Denyut Jantung'), findsOneWidget);
    expect(find.text('78'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.text('+1 bpm (MAX30102 IR Peak)'), findsOneWidget);

    expect(find.text('Optimal'), findsOneWidget);
    expect(find.text('Saturasi Oksigen'), findsOneWidget);
    expect(find.text('98'), findsOneWidget);
    expect(find.text('% SpO2'), findsOneWidget);
    expect(find.text('Stabil (R-Ratio: 0.81)'), findsOneWidget);
    expect(find.text('Live Stream'), findsNWidgets(2));

    expect(find.text('Afebrile (Normal)'), findsOneWidget);
    expect(find.text('Suhu Tubuh'), findsOneWidget);
    expect(find.text('36.7'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.text('Sensor NTC Stabil (±0.05°C)'), findsOneWidget);
    expect(find.text('Real-time'), findsOneWidget);

    await tester.tap(
      find.ancestor(
        of: find.byIcon(Icons.north_east).first,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(detailTaps, 1);
  });

  testWidgets('control buttons toggle pause and mark event', (
    WidgetTester tester,
  ) async {
    bool paused = false;
    bool eventMarked = false;

    Widget buildControl() => LiveTelemetryControls(
      isPaused: paused,
      onTogglePause: () => paused = !paused,
      onMarkEvent: () => eventMarked = true,
    );

    await _pump(tester, buildControl());
    expect(find.text('Pause Visual'), findsOneWidget);
    expect(find.text('Tandai Event'), findsOneWidget);

    await tester.tap(
      find.ancestor(
        of: find.text('Pause Visual'),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(paused, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: SingleChildScrollView(child: buildControl())),
      ),
    );
    expect(find.text('Lanjutkan Visual'), findsOneWidget);

    await tester.tap(
      find.ancestor(
        of: find.text('Tandai Event'),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(eventMarked, isTrue);

    expect(
      find.text(
        'Menjeda visualisasi tidak menghentikan akuisisi data sensor '
        'perangkat ESP32 ke server.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('session summary matches the supplied HTML values', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const LiveTelemetrySessionSummary(
        duration: Duration(minutes: 14, seconds: 35),
        packetCount: 87200,
        batteryPercent: 88,
      ),
    );

    expect(find.text('Durasi Sesi'), findsOneWidget);
    expect(find.text('00:14:35'), findsOneWidget);
    expect(find.text('Paket Data'), findsOneWidget);
    expect(find.text('87,200 pts'), findsOneWidget);
    expect(find.text('Baterai ESP32'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
  });

  testWidgets('3d body visualization card switches models and toggles rotate', (
    WidgetTester tester,
  ) async {
    String? activeSrc;
    bool? activeRotate;

    await _pump(
      tester,
      LiveTelemetryBody3dCard(
        measurement: null,
        isLive: true,
        viewerBuilder: (BuildContext context, String src, bool autoRotate) {
          activeSrc = src;
          activeRotate = autoRotate;
          return SizedBox(key: ValueKey<String>(src));
        },
      ),
    );

    expect(find.text('Visualisasi 3D Tubuh'), findsOneWidget);
    expect(find.text('3D Live'), findsOneWidget);
    expect(find.text('78 BPM'), findsOneWidget);
    expect(find.text('98% SpO2'), findsOneWidget);
    expect(find.text('36.7°C'), findsOneWidget);
    expect(activeSrc, 'assets/models/medisense_human_patient.glb');
    expect(activeRotate, isTrue);

    await tester.tap(find.text('Anatomi'));
    await tester.pumpAndSettle();
    expect(activeSrc, 'assets/models/medisense_human_rigged.glb');

    await tester.tap(find.text('Auto Putar'));
    await tester.pumpAndSettle();
    expect(find.text('Diam'), findsOneWidget);
    expect(activeRotate, isFalse);
  });
}
