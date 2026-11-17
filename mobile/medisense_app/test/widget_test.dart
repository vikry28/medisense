import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/widgets/empty_state.dart';
import 'package:medisense_app/core/ui/widgets/primary_button.dart';
import 'package:medisense_app/core/ui/widgets/status_pill.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('PrimaryButton shows its label and a spinner while loading', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: 'Sign in', onPressed: () {})),
    );

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpWidget(
      _wrap(PrimaryButton(label: 'Sign in', onPressed: () {}, loading: true)),
    );
    await tester.pump();

    expect(find.text('Sign in'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('StatusPill renders its label and icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const StatusPill(
          label: 'Online',
          tone: StatusTone.positive,
          icon: Icons.bolt,
        ),
      ),
    );

    expect(find.text('Online'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
  });

  testWidgets('EmptyState renders the title, message and action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          icon: Icons.sensors_off_outlined,
          title: 'No device paired yet',
          message: 'Pair your MediSense sensor to stream live vitals.',
          action: FilledButton(onPressed: () {}, child: const Text('Pair')),
        ),
      ),
    );

    expect(find.text('No device paired yet'), findsOneWidget);
    expect(
      find.text('Pair your MediSense sensor to stream live vitals.'),
      findsOneWidget,
    );
    expect(find.text('Pair'), findsOneWidget);
  });
}
