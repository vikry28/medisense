import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medisense_app/core/ui/app_theme.dart';
import 'package:medisense_app/core/ui/app_typography.dart';

void main() {
  group('AppTypography', () {
    test('light typography has expected font sizes and weights', () {
      final AppTypography light = AppTypography.light();

      expect(light.greetingTitle.fontSize, 17);
      expect(light.greetingTitle.fontWeight, FontWeight.w700);

      expect(light.greetingSubtitle.fontSize, 13.5);
      expect(light.greetingSubtitle.fontWeight, FontWeight.w400);

      expect(light.heroCardTitle.fontSize, 18);
      expect(light.heroCardTitle.fontWeight, FontWeight.w700);

      expect(light.sectionTitle.fontSize, 17);
      expect(light.sectionTitle.fontWeight, FontWeight.w700);

      expect(light.sectionAction.fontSize, 12.5);
      expect(light.sectionAction.fontWeight, FontWeight.w500);

      expect(light.cardTitle.fontSize, 15);
      expect(light.cardTitle.fontWeight, FontWeight.w700);

      expect(light.cardSubtitle.fontSize, 12.5);
      expect(light.cardSubtitle.fontWeight, FontWeight.w400);

      expect(light.chipActive.fontSize, 13.5);
      expect(light.chipActive.fontWeight, FontWeight.w600);

      expect(light.chipInactive.fontSize, 13.5);
      expect(light.chipInactive.fontWeight, FontWeight.w500);

      expect(light.badge.fontSize, 11);
      expect(light.badge.fontWeight, FontWeight.w600);

      expect(light.rating.fontSize, 12);
      expect(light.rating.fontWeight, FontWeight.w600);

      expect(light.metricValue.fontSize, 18);
      expect(light.metricValue.fontWeight, FontWeight.w800);

      expect(light.metricUnit.fontSize, 12);
      expect(light.metricUnit.fontWeight, FontWeight.w400);

      expect(light.meta.fontSize, 11.5);
      expect(light.meta.fontWeight, FontWeight.w500);
    });

    test('dark typography has expected dark mode colors', () {
      final AppTypography dark = AppTypography.dark();

      expect(dark.greetingTitle.color, const Color(0xFFF9FAFB));
      expect(dark.greetingSubtitle.color, const Color(0xFF94A3B8));
    });

    test('textTheme builds all M3 slots properly', () {
      final ColorScheme scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
      final TextTheme textTheme = AppTypography.textTheme(
        scheme,
        Brightness.light,
      );

      expect(textTheme.headlineSmall?.fontSize, 18);
      expect(textTheme.titleLarge?.fontSize, 17);
      expect(textTheme.titleMedium?.fontSize, 15);
      expect(textTheme.titleSmall?.fontSize, 14);
      expect(textTheme.bodyLarge?.fontSize, 15);
      expect(textTheme.bodyMedium?.fontSize, 13.5);
      expect(textTheme.bodySmall?.fontSize, 12);
      expect(textTheme.labelLarge?.fontSize, 13.5);
      expect(textTheme.labelMedium?.fontSize, 12.5);
      expect(textTheme.labelSmall?.fontSize, 11);
    });

    testWidgets('context.typography extension resolves from Theme', (
      WidgetTester tester,
    ) async {
      late AppTypography resolved;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              resolved = context.typography;
              return const Placeholder();
            },
          ),
        ),
      );

      expect(resolved.greetingTitle.fontSize, 17);
      expect(resolved.greetingTitle.fontWeight, FontWeight.w700);
    });
  });
}
