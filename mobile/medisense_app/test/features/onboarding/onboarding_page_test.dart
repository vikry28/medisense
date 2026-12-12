import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/widgets/onboarding_gate.dart';
import 'package:medisense_app/core/storage/cache_store.dart';
import 'package:medisense_app/features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  testWidgets('renders the first onboarding screen and remembers skip', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final CacheStore cache = InMemoryCacheStore();
    final OnboardingGate gate = OnboardingGate(cache);
    await gate.load();
    bool finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingPage(gate: gate, onFinished: () => finished = true),
      ),
    );
    await tester.pumpAndSettle();

    expect(gate.isCompleted, isFalse);
    expect(find.text('Kesehatan Anda,\nPrioritas Utama Kami'), findsOneWidget);
    expect(
      find.text(
        'Pantau tanda vital, ritme jantung, dan saturasi oksigen real-time '
        'langsung dari biosensor IoT cerdas.',
      ),
      findsOneWidget,
    );
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.text('GESER UNTUK MULAI'), findsOneWidget);
    expect(find.text('Sudah punya akun? Masuk di sini'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(gate.isCompleted, isTrue);
    expect(finished, isTrue);
  });

  test('completion persists in the settings cache', () async {
    final CacheStore cache = InMemoryCacheStore();
    final OnboardingGate gate = OnboardingGate(cache);
    await gate.load();

    await gate.complete();

    final OnboardingGate restored = OnboardingGate(cache);
    await restored.load();
    expect(restored.isCompleted, isTrue);
  });
}
