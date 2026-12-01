import 'package:material_ui/material_ui.dart';

/// Brand palette: neon accents on deep navy, taken from the ring-gauge
/// references. One colour per macro so rings, bars and charts match.
abstract final class AppColors {
  static const pink = Color(0xFFFF3EA5); // brand / primary
  static const lime = Color(0xFF8CF55B); // success, PRs
  static const blue = Color(0xFF4DA3FF);
  static const yellow = Color(0xFFFFD447);
  static const orange = Color(0xFFFF7A45);
  static const violet = Color(0xFFB66DFF);

  static const kcal = pink;
  static const protein = lime;
  static const carbs = blue;
  static const fat = yellow;

  static const navy = Color(0xFF11131F);
  static const navySurface = Color(0xFF1B1E2E);
  static const navyHigh = Color(0xFF262A3D);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  var scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.pink,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
      ).copyWith(
        primary: dark ? AppColors.pink : const Color(0xFFD81B7A),
        onPrimary: Colors.white,
        secondary: dark ? AppColors.lime : const Color(0xFF3F9E1F),
        tertiary: AppColors.blue,
      );
  if (dark) {
    scheme = scheme.copyWith(
      surface: AppColors.navy,
      surfaceContainerLowest: const Color(0xFF0C0E17),
      surfaceContainerLow: const Color(0xFF161928),
      surfaceContainer: AppColors.navySurface,
      surfaceContainerHigh: AppColors.navyHigh,
      surfaceContainerHighest: const Color(0xFF30354B),
    );
  }

  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: brightness);
  final text = base.textTheme.copyWith(
    headlineLarge: base.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
    titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: base.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
  );

  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? AppColors.navySurface : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      extendedTextStyle: const TextStyle(fontWeight: FontWeight.w800),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF0C0E17) : scheme.surfaceContainer,
      indicatorColor: scheme.primary.withValues(alpha: 0.22),
      labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(),
      selectedColor: scheme.primary.withValues(alpha: 0.25),
      checkmarkColor: scheme.primary,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.primary.withValues(alpha: 0.22) : null,
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}
