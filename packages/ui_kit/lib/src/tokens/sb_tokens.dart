import 'package:flutter/material.dart';

/// Design-system colours from UI_UX_GUIDELINES §3.1.
abstract final class SbColors {
  static const headerGradient = LinearGradient(
      colors: [Color(0xFFEE7A57), Color(0xFFE86848), Color(0xFFD8573A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight);
  static const buttonGradient = LinearGradient(
      colors: [Color(0xFFF08A5D), Color(0xFFE86848)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight);
  static const peach = Color(0xFFF8E0C8);
  static const primary = Color(0xFFE86848);
  static const primaryStrong = Color(0xFFB4492E);
  static const primaryContainer = Color(0xFFF8E8E0);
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
  static const background = Color(0xFFF8F0E8);
  static const onSurface = Color(0xFF263746);
  static const onSurfaceVariant = Color(0xFF56636E);
  static const outline = Color(0xFFDDD3C6);
  static const neutralContainer = Color(0xFFF0E8D8);
  static const metricTints = [
    Color(0xFFF8E0C8),
    Color(0xFFD8F0D8),
    primaryContainer,
    neutralContainer,
  ];
}

/// Four-point spacing grid, in logical pixels.
abstract final class SbSpacing {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0;
  static const xl = 20.0, xxl = 24.0, xxxl = 32.0;
  static const screen = lg, card = lg, listGap = md, minTarget = 48.0;
}

/// Shared component radii.
abstract final class SbRadius {
  static const double field = 12;
  static const card = 18.0, button = 16.0, input = 14.0;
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
      titleLarge: style(20, 28, FontWeight.w700),
      titleMedium: style(15, 22, FontWeight.w700),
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
