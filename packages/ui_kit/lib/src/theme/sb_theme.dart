import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';

/// Additional semantic colours available through ThemeData.
@immutable
class SbTheme extends ThemeExtension<SbTheme> {
  const SbTheme({
    this.accent = SbColors.accent,
    this.success = SbColors.success,
    this.warning = SbColors.warning,
    this.info = SbColors.info,
  });
  static const light = SbTheme();
  final Color accent, success, warning, info;

  @override
  SbTheme copyWith({
    Color? accent,
    Color? success,
    Color? warning,
    Color? info,
  }) =>
      SbTheme(
        accent: accent ?? this.accent,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        info: info ?? this.info,
      );

  @override
  SbTheme lerp(SbTheme? other, double t) => other == null
      ? this
      : SbTheme(
          accent: Color.lerp(accent, other.accent, t)!,
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          info: Color.lerp(info, other.info, t)!,
        );
}

/// Light-only mockup palette, with stronger coral for readable white labels.
ThemeData sbLightTheme(Locale locale) => ThemeData(
      useMaterial3: true,
      fontFamily: SbTypography.family,
      package: 'ui_kit',
      fontFamilyFallback: SbTypography.fallbacks,
      colorScheme: const ColorScheme.light(
        primary: SbColors.primaryStrong,
        onPrimary: SbColors.surface,
        primaryContainer: SbColors.primaryContainer,
        onPrimaryContainer: SbColors.onSurface,
        secondary: SbColors.accent,
        onSecondary: SbColors.surface,
        secondaryContainer: SbColors.neutralContainer,
        onSecondaryContainer: SbColors.onSurface,
        surface: SbColors.surface,
        onSurface: SbColors.onSurface,
        onSurfaceVariant: SbColors.onSurfaceVariant,
        error: SbColors.error,
        onError: SbColors.surface,
        errorContainer: SbColors.errorContainer,
        outline: SbColors.onSurfaceVariant,
        outlineVariant: SbColors.outline,
      ),
      scaffoldBackgroundColor: SbColors.background,
      textTheme: SbTypography.textTheme(locale),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      buttonTheme: const ButtonThemeData(alignedDropdown: true),
      visualDensity: VisualDensity.standard,
      extensions: const [SbTheme.light],
      appBarTheme: AppBarTheme(
        backgroundColor: SbColors.primaryStrong,
        foregroundColor: SbColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        titleTextStyle: SbTypography.textTheme(locale)
            .titleMedium
            ?.copyWith(color: SbColors.surface, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        color: SbColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SbRadius.card),
        ),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: SbColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SbRadius.card)),
        iconColor: SbColors.primaryStrong,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        backgroundColor: SbColors.neutralContainer,
        collapsedBackgroundColor: SbColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        collapsedShape: RoundedRectangleBorder(
            side: const BorderSide(color: SbColors.outline),
            borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SbColors.surface,
        selectedColor: SbColors.primaryContainer,
        side: const BorderSide(color: SbColors.outline),
        labelStyle: SbTypography.textTheme(locale)
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SbRadius.chip)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SbRadius.button),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 48, minHeight: 48),
        suffixIconConstraints:
            const BoxConstraints(minWidth: 48, minHeight: 48),
        filled: true,
        fillColor: SbColors.surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SbRadius.field),
          borderSide: BorderSide(
              color: SbColors.onSurfaceVariant.withValues(alpha: .8)),
        ),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SbRadius.field),
            borderSide:
                const BorderSide(color: SbColors.primaryStrong, width: 2)),
        disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SbRadius.field),
            borderSide: const BorderSide(color: SbColors.outline)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SbRadius.field),
            borderSide: const BorderSide(color: SbColors.error, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SbRadius.field),
            borderSide: const BorderSide(color: SbColors.error, width: 2)),
        helperMaxLines: 10,
        errorMaxLines: 10,
        hintStyle: SbTypography.textTheme(locale)
            .bodyLarge
            ?.copyWith(color: SbColors.onSurfaceVariant),
        helperStyle: SbTypography.textTheme(locale)
            .bodyMedium
            ?.copyWith(color: SbColors.onSurface, fontWeight: FontWeight.w600),
        errorStyle: SbTypography.textTheme(locale)
            .bodyMedium
            ?.copyWith(color: SbColors.error, fontWeight: FontWeight.w600),
        counterStyle: SbTypography.textTheme(locale)
            .bodySmall
            ?.copyWith(color: SbColors.onSurface, fontWeight: FontWeight.w600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SbRadius.field),
        ),
      ),
      dialogTheme: DialogThemeData(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentTextStyle: SbTypography.textTheme(locale).bodyMedium,
      ),
    );
