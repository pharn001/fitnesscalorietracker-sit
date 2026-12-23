import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Single source of truth for the "Fresh Energy" design token set.
/// All UI components MUST pull colors, radii, and shadows from [FreshEnergyTokens]
/// instead of hardcoding colors.
@immutable
class FreshEnergyTokens extends ThemeExtension<FreshEnergyTokens> {
  // Core tokens specified by the Fresh Energy palette
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentSecondary;
  final Color overGoal;
  final Color border;

  // Derived WCAG AA-safe semantic tokens (paired to the core palette)
  final Color surfaceSubtle;
  final Color accentText; // >= 4.5:1 on surface & background
  final Color accentButton; // >= 4.5:1 with onAccentButton
  final Color onAccentButton;
  final Color accentSecondaryText; // >= 4.5:1 on surface & background
  final Color overGoalText; // >= 4.5:1 on surface & background
  final Color water;
  final Color waterText; // >= 4.5:1 on surface & background
  final Color ringTrack;
  final List<BoxShadow> cardShadow;
  final double radius;
  final bool isDark;

  const FreshEnergyTokens({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSecondary,
    required this.overGoal,
    required this.border,
    required this.surfaceSubtle,
    required this.accentText,
    required this.accentButton,
    required this.onAccentButton,
    required this.accentSecondaryText,
    required this.overGoalText,
    required this.water,
    required this.waterText,
    required this.ringTrack,
    required this.cardShadow,
    this.radius = 16.0,
    required this.isDark,
  });

  /// Light mode token set — soft airy surface with delicate elevation shadows.
  static const FreshEnergyTokens light = FreshEnergyTokens(
    background: Color(0xFFF7FAF5),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF14211A),
    textSecondary: Color(0xFF5B6B62),
    accent: Color(0xFF1F9D5B),
    accentSecondary: Color(0xFFF59E0B),
    overGoal: Color(0xFFE8833A),
    border: Color(0xFFE3EAE5),
    surfaceSubtle: Color(0xFFEEF5F0),
    accentText: Color(0xFF157A45), // 5.26:1 on #FFFFFF, 5.0:1 on #F7FAF5
    accentButton: Color(0xFF167D47), // 5.05:1 with #FFFFFF
    onAccentButton: Color(0xFFFFFFFF),
    accentSecondaryText: Color(0xFF9A5B00), // 5.53:1 on #FFFFFF
    overGoalText: Color(0xFFAD4E0E), // 6.08:1 on #FFFFFF
    water: Color(0xFF0EA5E9),
    waterText: Color(0xFF0369A1), // 5.93:1 on #FFFFFF
    ringTrack: Color(0xFFE3EAE5),
    cardShadow: [
      BoxShadow(
        color: Color(0x0D14211A),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: Color(0x0614211A),
        blurRadius: 4,
        offset: Offset(0, 1),
      ),
    ],
    radius: 16.0,
    isDark: false,
  );

  /// Dark mode token set — crisp tonal separation without heavy shadows.
  static const FreshEnergyTokens dark = FreshEnergyTokens(
    background: Color(0xFF0F1115),
    surface: Color(0xFF1A1D24),
    textPrimary: Color(0xFFF2F5F3),
    textSecondary: Color(0xFF9AA5A0),
    accent: Color(0xFF8EE04A),
    accentSecondary: Color(0xFFFFB547),
    overGoal: Color(0xFFFF9A5C),
    border: Color(0xFF2A2F38),
    surfaceSubtle: Color(0xFF232732),
    accentText: Color(0xFF8EE04A), // 10.34:1 on #1A1D24
    accentButton: Color(0xFF8EE04A), // 11.68:1 with #0F1115
    onAccentButton: Color(0xFF0F1115),
    accentSecondaryText: Color(0xFFFFB547), // 9.50:1 on #1A1D24
    overGoalText: Color(0xFFFF9A5C), // 7.79:1 on #1A1D24
    water: Color(0xFF38BDF8),
    waterText: Color(0xFF38BDF8), // 8.50:1 on #1A1D24
    ringTrack: Color(0xFF2A2F38),
    cardShadow: [],
    radius: 16.0,
    isDark: true,
  );

  /// Subtle tinted fill helper for icon badges and status pills.
  Color tint(Color base, {double? opacity}) {
    return base.withValues(alpha: opacity ?? (isDark ? 0.16 : 0.12));
  }

  /// Large bold numeric typography in Plus Jakarta Sans with tabular figures.
  TextStyle numberStyle({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? textPrimary,
      height: height,
      letterSpacing: letterSpacing ?? -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static FreshEnergyTokens of(BuildContext context) {
    final ext = Theme.of(context).extension<FreshEnergyTokens>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  FreshEnergyTokens copyWith({
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentSecondary,
    Color? overGoal,
    Color? border,
    Color? surfaceSubtle,
    Color? accentText,
    Color? accentButton,
    Color? onAccentButton,
    Color? accentSecondaryText,
    Color? overGoalText,
    Color? water,
    Color? waterText,
    Color? ringTrack,
    List<BoxShadow>? cardShadow,
    double? radius,
    bool? isDark,
  }) {
    return FreshEnergyTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      overGoal: overGoal ?? this.overGoal,
      border: border ?? this.border,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      accentText: accentText ?? this.accentText,
      accentButton: accentButton ?? this.accentButton,
      onAccentButton: onAccentButton ?? this.onAccentButton,
      accentSecondaryText: accentSecondaryText ?? this.accentSecondaryText,
      overGoalText: overGoalText ?? this.overGoalText,
      water: water ?? this.water,
      waterText: waterText ?? this.waterText,
      ringTrack: ringTrack ?? this.ringTrack,
      cardShadow: cardShadow ?? this.cardShadow,
      radius: radius ?? this.radius,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  FreshEnergyTokens lerp(ThemeExtension<FreshEnergyTokens>? other, double t) {
    if (other is! FreshEnergyTokens) return this;
    return FreshEnergyTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      overGoal: Color.lerp(overGoal, other.overGoal, t)!,
      border: Color.lerp(border, other.border, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentButton: Color.lerp(accentButton, other.accentButton, t)!,
      onAccentButton: Color.lerp(onAccentButton, other.onAccentButton, t)!,
      accentSecondaryText:
          Color.lerp(accentSecondaryText, other.accentSecondaryText, t)!,
      overGoalText: Color.lerp(overGoalText, other.overGoalText, t)!,
      water: Color.lerp(water, other.water, t)!,
      waterText: Color.lerp(waterText, other.waterText, t)!,
      ringTrack: Color.lerp(ringTrack, other.ringTrack, t)!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      radius: lerpDouble(radius, other.radius, t) ?? 16.0,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension FreshEnergyContext on BuildContext {
  FreshEnergyTokens get fresh => FreshEnergyTokens.of(this);
}

/// Builds complete Material 3 Light and Dark [ThemeData] powered by [FreshEnergyTokens].
class FreshEnergyTheme {
  static ThemeData light() => _build(FreshEnergyTokens.light);
  static ThemeData dark() => _build(FreshEnergyTokens.dark);

  static ThemeData _build(FreshEnergyTokens tokens) {
    final brightness = tokens.isDark ? Brightness.dark : Brightness.light;
    final laoFallback = GoogleFonts.notoSansLao().fontFamily;
    final fallbacks = <String>[
      ?laoFallback,
      'Noto Sans Lao',
      'DejaVu Sans',
      'sans-serif',
    ];

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
      bodyColor: tokens.textPrimary,
      displayColor: tokens.textPrimary,
      fontFamilyFallback: fallbacks,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accentButton,
      onPrimary: tokens.onAccentButton,
      secondary: tokens.accentSecondary,
      onSecondary: tokens.isDark ? tokens.background : tokens.textPrimary,
      error: tokens.overGoal,
      onError: tokens.isDark ? tokens.background : tokens.textPrimary,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.surfaceSubtle,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.border,
      outlineVariant: tokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: tokens.accent,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      fontFamilyFallback: fallbacks,
      textTheme: baseTextTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: tokens.textPrimary,
        ).copyWith(fontFamilyFallback: fallbacks),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          side: BorderSide(color: tokens.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.tint(tokens.accent, opacity: tokens.isDark ? 0.20 : 0.14),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.accentText : tokens.textSecondary,
            fontFamilyFallback: fallbacks,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? tokens.accentText : tokens.textSecondary,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
          side: BorderSide(color: tokens.border, width: 1),
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ).copyWith(fontFamilyFallback: fallbacks),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: tokens.textSecondary,
          fontFamilyFallback: fallbacks,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceSubtle,
        labelStyle: TextStyle(color: tokens.textSecondary, height: 1.3),
        floatingLabelStyle: TextStyle(
          color: tokens.accentText,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        hintStyle: TextStyle(color: tokens.textSecondary),
        prefixIconColor: tokens.textSecondary,
        suffixIconColor: tokens.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.accent, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.overGoal, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.overGoal, width: 1.8),
        ),
        errorStyle: TextStyle(color: tokens.overGoalText, fontWeight: FontWeight.w500),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return tokens.accentButton;
            }
            return tokens.surfaceSubtle;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return tokens.onAccentButton;
            }
            return tokens.textPrimary;
          }),
          side: WidgetStateProperty.all(BorderSide(color: tokens.border)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: WidgetStateProperty.all(
            TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: fallbacks,
            ),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.accentButton,
          foregroundColor: tokens.onAccentButton,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          side: BorderSide(color: tokens.border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accentText,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.accentButton,
        foregroundColor: tokens.onAccentButton,
        elevation: tokens.isDark ? 0 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceSubtle,
        selectedColor: tokens.tint(tokens.accent, opacity: tokens.isDark ? 0.24 : 0.16),
        side: BorderSide(color: tokens.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.isDark ? tokens.surfaceSubtle : tokens.textPrimary,
        contentTextStyle: TextStyle(
          color: tokens.isDark ? tokens.textPrimary : tokens.surface,
          fontWeight: FontWeight.w500,
          fontFamilyFallback: fallbacks,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
