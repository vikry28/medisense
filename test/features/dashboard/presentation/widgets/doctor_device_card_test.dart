import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/features/dashboard/presentation/widgets/doctor_device_card.dart';

void main() {
  testWidgets('DoctorDeviceCard renders all details from UI spec', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    bool called = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: DoctorDeviceCard(
            onTap: () => tapped = true,
            onCallPressed: () => called = true,
          ),
        ),
      ),
    );

    expect(find.text('Dr. Theresa Webb'), findsOneWidget);
    expect(find.text('7 years experienced'), findsOneWidget);
    expect(find.text('5.0'), findsOneWidget);
    expect(find.text('(2,562)'), findsOneWidget);
    expect(find.text('Cardiologist / Telemetry'), findsOneWidget);
    expect(find.text('Specialist'), findsOneWidget);
    expect(find.byIcon(Icons.call), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));

    await tester.tap(find.byIcon(Icons.call));
    await tester.pump();
    expect(called, isTrue);

    await tester.tap(find.text('Dr. Theresa Webb'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
