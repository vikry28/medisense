import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/widgets/slide_to_start_button.dart';

Widget _wrap(VoidCallback onCompleted) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 320,
          child: SlideToStartButton(onCompleted: onCompleted),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the swipe label and a leading thumb', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrap(() {}));

    expect(find.text('GESER UNTUK MULAI'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });

  testWidgets('completes after a sufficiently long drag', (
    WidgetTester tester,
  ) async {
    int completed = 0;
    await tester.pumpWidget(_wrap(() => completed++));

    await tester.drag(find.byType(SlideToStartButton), const Offset(240, 0));
    await tester.pumpAndSettle();

    expect(completed, 1);
  });

  testWidgets('a short drag springs back without completing', (
    WidgetTester tester,
  ) async {
    int completed = 0;
    await tester.pumpWidget(_wrap(() => completed++));

    await tester.drag(find.byType(SlideToStartButton), const Offset(60, 0));
    await tester.pumpAndSettle();

    expect(completed, 0);
  });
}
