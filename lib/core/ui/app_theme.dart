import 'package:material_ui/material_ui.dart';

import 'app_typography.dart';

class AppColors {
  const AppColors._();

  static const Color brand = Color(0xFF0F8C7B);
  static const Color heartRate = Color(0xFFE04A5F);
  static const Color spo2 = Color(0xFF3B82F6);
  static const Color temperature = Color(0xFFE28A2B);
  static const Color ecg = Color(0xFF11B886);

  static const Color online = Color(0xFF2E9E5B);
  static const Color offline = Color(0xFF8A94A6);
  static const Color warning = Color(0xFFC77D00);
  static const Color danger = Color(0xFFD64550);

  /// Lifts a saturated colour so it stays legible on a dark surface.
  static Color adaptive(Brightness brightness, Color color) {
    if (brightness == Brightness.light) return color;
    return Color.lerp(color, Colors.white, 0.38) ?? color;
  }

  static Color scaffoldBackground(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF0B131B)
        : const Color(0xFFF4F6F9);
  }

  static Color cardBackground(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF131F2B)
        : Colors.white;
  }

  static Color cardBorder(Brightness brightness) {
    return brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xCCF1F5F9);
  }

  static Color subtleSurface(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF1E2D3D)
        : const Color(0xFFF1F5F9);
  }

  static Color primaryText(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFF9FAFB)
        : const Color(0xFF0F172A);
  }

  static Color secondaryText(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
  }
}

class AppRadii {
  const AppRadii._();

  static const double card = 24;
  static const double control = 16;
  static const double pill = 999;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius controlBorder = BorderRadius.all(
    Radius.circular(control),
  );
}

/// Material 3 light and dark themes for MediSense.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    );
    final ThemeData base = ThemeData(colorScheme: scheme);
    final TextTheme text = AppTypography.textTheme(scheme, brightness);

    final RoundedRectangleBorder cardShape = RoundedRectangleBorder(
      borderRadius: AppRadii.cardBorder,
      side: BorderSide(color: AppColors.cardBorder(brightness)),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.scaffoldBackground(brightness),
      extensions: <ThemeExtension<dynamic>>[
        AppTypography.fromBrightness(brightness),
      ],
      textTheme: text,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.scaffoldBackground(brightness),
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground(brightness),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brightness == Brightness.dark
              ? const Color(0xFF005CAB)
              : const Color(0xFF22323A),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadii.pill)),
          ),
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadii.pill)),
          ),
          textStyle: text.labelLarge,
          side: BorderSide(color: AppColors.cardBorder(brightness)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: text.labelLarge),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.controlBorder,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.controlBorder,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.controlBorder,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.controlBorder,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.controlBorder,
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          text.labelSmall ?? const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelMedium,
      ),
      listTileTheme: ListTileThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.controlBorder,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.controlBorder,
        ),
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicator: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: AppRadii.controlBorder,
        ),
        labelColor: scheme.onPrimaryContainer,
        unselectedLabelColor: scheme.onSurfaceVariant,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
    );
  }
}
