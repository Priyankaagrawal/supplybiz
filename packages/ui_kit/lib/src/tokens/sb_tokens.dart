import 'package:flutter/material.dart';

/// Design-system colours from UI_UX_GUIDELINES §3.1.
abstract final class SbColors {
  static const headerGradient = LinearGradient(
      colors: [Color(0xFFD63C00), Color(0xFFD64000), Color(0xFFC74000)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight);
  static const buttonGradient = LinearGradient(
      colors: [Color(0xFFD63F00), Color(0xFFC23800)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight);
  static const peach = Color(0xFFFFE9D7);
  static const primary = Color(0xFFFF6B00);
  static const primaryStrong = Color(0xFFBE3D00);
  static const primaryContainer = Color(0xFFFFEEE3);
  static const accent = primaryStrong;
  static const accentContainer = primaryContainer;
  static const success = Color(0xFF067647);
  static const successContainer = Color(0xFFDCFAE6);
  static const warning = Color(0xFFB54708);
  static const warningContainer = Color(0xFFFEF0C7);
  static const error = Color(0xFFB42318);
  static const errorContainer = Color(0xFFFEE4E2);
  static const info = Color(0xFF175CD3);
  static const infoContainer = Color(0xFFD1E9FF);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFFFFAF6);
  static const onSurface = Color(0xFF10131C);
  static const onSurfaceVariant = Color(0xFF59616E);
  static const outline = Color(0xFFE1E3E8);
  static const neutralContainer = Color(0xFFF7F4F0);
  static const metricTints = [
    Color(0xFFFFE9D7),
    Color(0xFFD8F0D8),
    primaryContainer,
    neutralContainer,
  ];
}

/// Four-point spacing grid, in logical pixels.
abstract final class SbSpacing {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0;
  static const xl = 20.0, xxl = 24.0, xxxl = 32.0;
  static const screen = md, card = 10.0, listGap = sm, minTarget = 48.0;
}

/// Shared insets keep screen and card spacing consistent across features.
abstract final class SbInsets {
  static const screen = EdgeInsets.all(SbSpacing.screen);
  static const card = EdgeInsets.all(SbSpacing.card);
}

/// Shared component radii.
abstract final class SbRadius {
  static const double field = 12;
  static const card = 20.0, button = 14.0, input = 14.0;
  static const chip = 20.0, sheet = 24.0;
}

/// Bundled English fonts and scalable type ramp.
abstract final class SbTypography {
  static const family = 'Manrope';
  static const fallbacks = [
    'Inter',
    'system-ui',
    '-apple-system',
    'Segoe UI',
    'Roboto',
    'sans-serif'
  ];
  static TextTheme textTheme(Locale locale) {
    TextStyle style(double size, double line, FontWeight weight) => TextStyle(
          fontFamily: family,
          package: 'ui_kit',
          fontFamilyFallback: fallbacks,
          fontSize: size,
          height: line / size,
          fontWeight: weight,
          color: SbColors.onSurface,
        );
    return TextTheme(
      displaySmall: style(28, 36, FontWeight.w800),
      headlineSmall: style(22, 30, FontWeight.w800),
      headlineMedium: style(26, 34, FontWeight.w800),
      headlineLarge: style(30, 38, FontWeight.w800),
      titleLarge: style(20, 28, FontWeight.w800),
      titleMedium: style(15, 22, FontWeight.w800),
      titleSmall: style(14, 20, FontWeight.w700),
      bodyLarge: style(16, 24, FontWeight.w400),
      bodyMedium: style(14, 20, FontWeight.w500),
      bodySmall: style(12, 18, FontWeight.w500),
      labelLarge: style(15, 20, FontWeight.w700),
      labelMedium: style(13, 18, FontWeight.w600),
      labelSmall: style(12, 16, FontWeight.w600),
    );
  }

  static TextStyle amountLarge(Locale locale) =>
      textTheme(locale).headlineSmall!.copyWith(
        fontSize: 24,
        height: 32 / 24,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
