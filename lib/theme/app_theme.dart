import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class AppColors {
  static const cream = Color(0xFFF3F0E8);
  static const paper = Color(0xFFFFFDF8);
  static const forest = Color(0xFF123B31);
  static const forestDeep = Color(0xFF0B2922);
  static const sage = Color(0xFFAABBA6);
  static const sageSoft = Color(0xFFDCE4D8);
  static const mint = Color(0xFFBEE2C7);
  static const amber = Color(0xFFE6A45B);
  static const ink = Color(0xFF17201D);
  static const inkMuted = Color(0xFF626B67);
  static const line = Color(0xFFE3E3DC);
  static const success = Color(0xFF2B765B);
  static const danger = Color(0xFFB84E4A);
}

abstract final class AppSpace {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.forest,
      onPrimary: AppColors.paper,
      secondary: AppColors.amber,
      onSecondary: AppColors.ink,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      fontFamily: 'AdwaitaSans',
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: const TextStyle(
          fontSize: 36,
          height: 1.05,
          letterSpacing: -1.2,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        headlineLarge: const TextStyle(
          fontSize: 32,
          height: 1.08,
          letterSpacing: -0.9,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        headlineMedium: const TextStyle(
          fontSize: 24,
          height: 1.16,
          letterSpacing: -0.45,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        titleMedium: const TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyLarge: const TextStyle(
          fontSize: 16,
          height: 1.48,
          fontWeight: FontWeight.w400,
          color: AppColors.ink,
        ),
        bodyMedium: const TextStyle(
          fontSize: 15,
          height: 1.42,
          fontWeight: FontWeight.w400,
          color: AppColors.ink,
        ),
        bodySmall: const TextStyle(
          fontSize: 13,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: AppColors.inkMuted,
        ),
        labelLarge: const TextStyle(
          fontSize: 15,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.cream,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.paper,
        showDragHandle: true,
        dragHandleColor: AppColors.sage,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.forestDeep,
        contentTextStyle:
            base.textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(20),
      ),
      dividerColor: AppColors.line,
    );
  }
}

extension ThemeX on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
}
