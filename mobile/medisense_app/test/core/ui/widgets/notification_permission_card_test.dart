import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/permissions/notification_permission.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/widgets/notification_permission_card.dart';
import 'package:mocktail/mocktail.dart';

class _MockPermissions extends Mock implements NotificationPermissionService {}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  late _MockPermissions permissions;

  setUp(() {
    permissions = _MockPermissions();
  });

  Future<void> pumpCard(WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(NotificationPermissionCard(service: permissions)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows an enabled state when the permission is granted', (
    WidgetTester tester,
  ) async {
    when(() => permissions.status())
        .thenAnswer((_) async => NotificationPermissionState.granted);

    await pumpCard(tester);

    expect(find.text('Notifikasi diizinkan'), findsOneWidget);
    expect(find.text('Izinkan'), findsNothing);
  });

  testWidgets('requests the permission from the denied state', (
    WidgetTester tester,
  ) async {
    when(() => permissions.status())
        .thenAnswer((_) async => NotificationPermissionState.denied);
    when(() => permissions.request())
        .thenAnswer((_) async => NotificationPermissionState.granted);

    await pumpCard(tester);
    expect(find.text('Notifikasi nonaktif'), findsOneWidget);

    await tester.tap(find.text('Izinkan'));
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi diizinkan'), findsOneWidget);
    verify(() => permissions.request()).called(1);
  });

  testWidgets('offers settings when the permission is blocked', (
    WidgetTester tester,
  ) async {
    when(() => permissions.status())
        .thenAnswer((_) async => NotificationPermissionState.permanentlyDenied);
    when(() => permissions.openSettings()).thenAnswer((_) async => true);

    await pumpCard(tester);
    expect(find.text('Notifikasi diblokir'), findsOneWidget);

    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    verify(() => permissions.openSettings()).called(1);
  });
}
