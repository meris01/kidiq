import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// KidIQ color palette — Duolingo-inspired: playful but clean.
class AppColors {
  AppColors._();

  // Surfaces
  static const Color background = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFF7F7F7);
  static const Color border = Color(0xFFE5E5E5);

  // Brand
  static const Color primary = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF5B21B6);
  static const Color primaryLight = Color(0xFFEDE4FD);

  // Accents
  static const Color amber = Color(0xFFFFC800);
  static const Color amberDark = Color(0xFFE0A500);
  static const Color skyBlue = Color(0xFF1CB0F6);
  static const Color skyBlueDark = Color(0xFF1899D6);
  static const Color green = Color(0xFF58CC02);
  static const Color greenDark = Color(0xFF46A302);
  static const Color red = Color(0xFFFF4B4B);
  static const Color redDark = Color(0xFFD33B3B);

  // Text
  static const Color text = Color(0xFF3C3C3C);
  static const Color textSecondary = Color(0xFF8A8A8A);

  // Disabled / locked states
  static const Color locked = Color(0xFFE5E5E5);
  static const Color lockedDark = Color(0xFFCFCFCF);
  static const Color lockedIcon = Color(0xFFAFAFAF);
}

/// Shared sizing tokens.
class AppSizes {
  AppSizes._();

  static const double cardRadius = 16;
  static const double buttonHeight = 52;
  static const double buttonEdge = 4; // solid 3D bottom edge
  static const double screenPadding = 20;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final baseTextTheme = GoogleFonts.nunitoTextTheme();

    final textTheme = baseTextTheme.copyWith(
      // Headings — Nunito ExtraBold
      displayLarge: baseTextTheme.displayLarge!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      displayMedium: baseTextTheme.displayMedium!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      displaySmall: baseTextTheme.displaySmall!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      headlineLarge: baseTextTheme.headlineLarge!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      headlineMedium: baseTextTheme.headlineMedium!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      headlineSmall: baseTextTheme.headlineSmall!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      titleLarge: baseTextTheme.titleLarge!
          .copyWith(fontWeight: FontWeight.w800, color: AppColors.text),
      titleMedium: baseTextTheme.titleMedium!
          .copyWith(fontWeight: FontWeight.w700, color: AppColors.text),
      titleSmall: baseTextTheme.titleSmall!
          .copyWith(fontWeight: FontWeight.w700, color: AppColors.text),
      // Body — Nunito SemiBold
      bodyLarge: baseTextTheme.bodyLarge!
          .copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
      bodyMedium: baseTextTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
      bodySmall: baseTextTheme.bodySmall!
          .copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
      // Buttons / labels — Nunito Bold
      labelLarge: baseTextTheme.labelLarge!
          .copyWith(fontWeight: FontWeight.w700, color: AppColors.text),
      labelMedium: baseTextTheme.labelMedium!
          .copyWith(fontWeight: FontWeight.w700, color: AppColors.text),
      labelSmall: baseTextTheme.labelSmall!
          .copyWith(fontWeight: FontWeight.w700, color: AppColors.textSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.skyBlue,
        onSecondary: Colors.white,
        tertiary: AppColors.amber,
        error: AppColors.red,
        onError: Colors.white,
        surface: AppColors.background,
        onSurface: AppColors.text,
        outline: AppColors.border,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 2,
        space: 2,
      ),
      cardTheme: CardThemeData(
        color: AppColors.background,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.primaryLight,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium!.copyWith(fontSize: 12),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.lockedIcon,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.divider,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
