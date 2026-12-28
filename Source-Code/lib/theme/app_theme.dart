import 'package:material_ui/material_ui.dart';

import '../models/place.dart';

class AppColors {
  static const Color navy = Color(0xFF10234D);
  static const Color deepNavy = Color(0xFF08142E);
  static const Color purple = Color(0xFF6D28D9);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color softPink = Color(0xFFF9A8D4);
  static const Color pink = Color(0xFFEC4899);
  static const Color blush = Color(0xFFFFF1F7);
  static const Color white = Colors.white;
  static const Color lightBackground = Color(0xFFF7F8FC);
  static const Color darkBackground = Color(0xFF070F22);
  static const Color darkSurface = Color(0xFF101C3A);
  static const Color darkCard = Color(0xFF162449);
  static const Color danger = Color(0xFFE11D48);
  static const Color success = Color(0xFF16A34A);
  static const Color lightBorder = Color(0xFFE3E8F4);
  static const Color darkBorder = Color(0xFF273A66);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [navy, Color(0xFF4C1D95), purple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFDB2777), Color(0xFFF472B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

extension PlaceCategoryStyle on PlaceCategory {
  Color get color {
    switch (this) {
      case PlaceCategory.policeBooth:
        return AppColors.navy;
      case PlaceCategory.helpDesk:
        return AppColors.purple;
      case PlaceCategory.wellLitPublicPlace:
        return AppColors.pink;
    }
  }

  Color get softColor {
    switch (this) {
      case PlaceCategory.policeBooth:
        return const Color(0xFFE8EEFC);
      case PlaceCategory.helpDesk:
        return const Color(0xFFF1EAFE);
      case PlaceCategory.wellLitPublicPlace:
        return const Color(0xFFFFEAF4);
    }
  }
}

class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.navy,
          onPrimary: Colors.white,
          secondary: AppColors.purple,
          onSecondary: Colors.white,
          tertiary: AppColors.pink,
          surface: Colors.white,
          onSurface: const Color(0xFF111A2E),
          error: AppColors.danger,
        );
    return _base(scheme, AppColors.lightBackground);
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFB4C6FF),
          onPrimary: AppColors.deepNavy,
          secondary: const Color(0xFFD8B4FE),
          onSecondary: const Color(0xFF231042),
          tertiary: AppColors.softPink,
          surface: AppColors.darkSurface,
          onSurface: const Color(0xFFF3F5FF),
          error: const Color(0xFFFDA4AF),
        );
    return _base(scheme, AppColors.darkBackground);
  }

  static ThemeData _base(ColorScheme scheme, Color background) {
    final isDark = scheme.brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFFF3F5FF)
        : const Color(0xFF111A2E);
    final muted = isDark ? const Color(0xFFA9B7DA) : const Color(0xFF5A6785);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: textColor,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: textColor,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
        bodyLarge: TextStyle(fontSize: 15, height: 1.45, color: textColor),
        bodyMedium: TextStyle(fontSize: 13.5, height: 1.45, color: muted),
        bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),
        labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.darkCard : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.secondary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.8),
        ),
        labelStyle: TextStyle(color: muted),
        hintStyle: TextStyle(color: muted.withValues(alpha: 0.7)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFC9D3E8),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? AppColors.violet.withValues(alpha: 0.28)
            : AppColors.purple.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? (isDark ? const Color(0xFFD8B4FE) : AppColors.purple)
                : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? (isDark ? const Color(0xFFD8B4FE) : AppColors.purple)
                : muted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        thickness: 1,
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
    );
  }
}
