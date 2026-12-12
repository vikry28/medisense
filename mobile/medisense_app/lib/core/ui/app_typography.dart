import 'package:material_ui/material_ui.dart';

class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.greetingTitle,
    required this.greetingSubtitle,
    required this.heroCardTitle,
    required this.heroCardSubtitle,
    required this.sectionTitle,
    required this.sectionAction,
    required this.cardTitle,
    required this.cardSubtitle,
    required this.chipActive,
    required this.chipInactive,
    required this.badge,
    required this.rating,
    required this.metricValue,
    required this.metricUnit,
    required this.meta,
  });

  /// "Hello, Ralph 😊" - Top bar greeting title (17sp, w700, tight tracking)
  final TextStyle greetingTitle;

  /// "How are you today?" - Top bar greeting subtitle (13.5sp, w400, muted)
  final TextStyle greetingSubtitle;

  /// "Dr. Theresa Webb" - Featured hero card title (18sp, w700)
  final TextStyle heroCardTitle;

  /// "7 years experienced" - Featured hero card subtitle (13sp, w400, muted)
  final TextStyle heroCardSubtitle;

  /// "Nearby Top Specialists" - Section header (17sp, w700, tight tracking)
  final TextStyle sectionTitle;

  /// "See all" - Section action button (12.5sp, w500, muted slate)
  final TextStyle sectionAction;

  /// "Dr. Floyd Miles" / "Dr. Jacob Jones" - Card item title (15sp, w700)
  final TextStyle cardTitle;

  /// "Cosmetic Dentist" / "Pediatric Dentist" - Card item subtitle (12.5sp, w400)
  final TextStyle cardSubtitle;

  /// "Dentist" - Active category chip (13.5sp, w600, crisp white)
  final TextStyle chipActive;

  /// "Specialist" / "Labs & Test" - Inactive category chip (13.5sp, w500)
  final TextStyle chipInactive;

  /// "Available" / "BLE v5.2" - Small pill badge label (11sp, w600)
  final TextStyle badge;

  /// "5.0 (2,562)" - Rating score and review count (12sp, w600)
  final TextStyle rating;

  /// "$50", "98", "72" - Large prominent numerical / vitals value (18sp, w800)
  final TextStyle metricValue;

  /// "/hour", "bpm", "%" - Vitals unit descriptor (12sp, w400, muted)
  final TextStyle metricUnit;

  /// "11km" - Trailing distance or metadata caption (11.5sp, w500, subtle)
  final TextStyle meta;

  factory AppTypography.light() {
    const Color primaryText = Color(0xFF111827);
    const Color secondaryText = Color(0xFF6B7280);
    const Color tertiaryText = Color(0xFF9CA3AF);

    return const AppTypography(
      greetingTitle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primaryText,
      ),
      greetingSubtitle: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondaryText,
      ),
      heroCardTitle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: primaryText,
      ),
      heroCardSubtitle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondaryText,
      ),
      sectionTitle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primaryText,
      ),
      sectionAction: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: secondaryText,
      ),
      cardTitle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
        color: primaryText,
      ),
      cardSubtitle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: secondaryText,
      ),
      chipActive: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Colors.white,
      ),
      chipInactive: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: Color(0xFF374151),
      ),
      badge: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
        color: Color(0xFF4B5563),
      ),
      rating: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Color(0xFF374151),
      ),
      metricValue: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: primaryText,
      ),
      metricUnit: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.2,
        color: secondaryText,
      ),
      meta: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: tertiaryText,
      ),
    );
  }

  /// Factory creating [AppTypography] for dark mode.
  factory AppTypography.dark() {
    const Color primaryText = Color(0xFFF9FAFB);
    const Color secondaryText = Color(0xFF94A3B8);
    const Color tertiaryText = Color(0xFF64748B);

    return const AppTypography(
      greetingTitle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primaryText,
      ),
      greetingSubtitle: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondaryText,
      ),
      heroCardTitle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: primaryText,
      ),
      heroCardSubtitle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondaryText,
      ),
      sectionTitle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primaryText,
      ),
      sectionAction: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: secondaryText,
      ),
      cardTitle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
        color: primaryText,
      ),
      cardSubtitle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: secondaryText,
      ),
      chipActive: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Colors.white,
      ),
      chipInactive: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: Color(0xFFE2E8F0),
      ),
      badge: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
        color: Color(0xFFCBD5E1),
      ),
      rating: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Color(0xFFE2E8F0),
      ),
      metricValue: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
        color: primaryText,
      ),
      metricUnit: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.2,
        color: secondaryText,
      ),
      meta: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: tertiaryText,
      ),
    );
  }

  factory AppTypography.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark
        ? AppTypography.dark()
        : AppTypography.light();
  }

  static TextTheme textTheme(ColorScheme scheme, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color onSurface = scheme.onSurface;
    final Color onSurfaceVariant = scheme.onSurfaceVariant;
    final Color outline = scheme.outline;

    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.2,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.22,
        color: onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.28,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.3,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: onSurfaceVariant,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF374151),
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
        color: outline,
      ),
    );
  }

  static AppTypography of(BuildContext context) {
    final AppTypography? extension = Theme.of(context)
        .extension<AppTypography>();
    if (extension != null) {
      return extension;
    }
    return AppTypography.fromBrightness(Theme.of(context).brightness);
  }

  @override
  ThemeExtension<AppTypography> copyWith({
    TextStyle? greetingTitle,
    TextStyle? greetingSubtitle,
    TextStyle? heroCardTitle,
    TextStyle? heroCardSubtitle,
    TextStyle? sectionTitle,
    TextStyle? sectionAction,
    TextStyle? cardTitle,
    TextStyle? cardSubtitle,
    TextStyle? chipActive,
    TextStyle? chipInactive,
    TextStyle? badge,
    TextStyle? rating,
    TextStyle? metricValue,
    TextStyle? metricUnit,
    TextStyle? meta,
  }) {
    return AppTypography(
      greetingTitle: greetingTitle ?? this.greetingTitle,
      greetingSubtitle: greetingSubtitle ?? this.greetingSubtitle,
      heroCardTitle: heroCardTitle ?? this.heroCardTitle,
      heroCardSubtitle: heroCardSubtitle ?? this.heroCardSubtitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      sectionAction: sectionAction ?? this.sectionAction,
      cardTitle: cardTitle ?? this.cardTitle,
      cardSubtitle: cardSubtitle ?? this.cardSubtitle,
      chipActive: chipActive ?? this.chipActive,
      chipInactive: chipInactive ?? this.chipInactive,
      badge: badge ?? this.badge,
      rating: rating ?? this.rating,
      metricValue: metricValue ?? this.metricValue,
      metricUnit: metricUnit ?? this.metricUnit,
      meta: meta ?? this.meta,
    );
  }

  @override
  ThemeExtension<AppTypography> lerp(
    covariant ThemeExtension<AppTypography>? other,
    double t,
  ) {
    if (other is! AppTypography) {
      return this;
    }
    return AppTypography(
      greetingTitle: TextStyle.lerp(greetingTitle, other.greetingTitle, t)!,
      greetingSubtitle: TextStyle.lerp(
        greetingSubtitle,
        other.greetingSubtitle,
        t,
      )!,
      heroCardTitle: TextStyle.lerp(heroCardTitle, other.heroCardTitle, t)!,
      heroCardSubtitle: TextStyle.lerp(
        heroCardSubtitle,
        other.heroCardSubtitle,
        t,
      )!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      sectionAction: TextStyle.lerp(sectionAction, other.sectionAction, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      cardSubtitle: TextStyle.lerp(cardSubtitle, other.cardSubtitle, t)!,
      chipActive: TextStyle.lerp(chipActive, other.chipActive, t)!,
      chipInactive: TextStyle.lerp(chipInactive, other.chipInactive, t)!,
      badge: TextStyle.lerp(badge, other.badge, t)!,
      rating: TextStyle.lerp(rating, other.rating, t)!,
      metricValue: TextStyle.lerp(metricValue, other.metricValue, t)!,
      metricUnit: TextStyle.lerp(metricUnit, other.metricUnit, t)!,
      meta: TextStyle.lerp(meta, other.meta, t)!,
    );
  }
}

extension TypographyX on BuildContext {
  AppTypography get typography => AppTypography.of(this);
}
