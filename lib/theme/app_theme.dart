import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tema único de la app: colores, tipografía y componentes.
abstract final class AppTheme {
  /// Títulos, fechas y cifras.
  static TextStyle display(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.barlowCondensed(fontSize: size, fontWeight: weight, color: color, height: 1.05);

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.green,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.limeSoft,
      onPrimaryContainer: AppColors.greenDark,
      secondary: AppColors.lime,
      onSecondary: AppColors.greenDark,
      tertiary: AppColors.clay,
      onTertiary: AppColors.white,
      error: AppColors.clay,
      onError: AppColors.white,
      surface: AppColors.ivory,
      onSurface: AppColors.graphite,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.white,
      surfaceContainer: AppColors.white,
      surfaceContainerHigh: AppColors.white,
      surfaceContainerHighest: AppColors.border,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = GoogleFonts.barlowTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.graphite, displayColor: AppColors.graphite);
    final radius12 = BorderRadius.circular(14);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ivory,
      textTheme: text.copyWith(
        headlineMedium: display(30, color: AppColors.green),
        headlineSmall: display(26, color: AppColors.green),
        titleLarge: display(22, color: AppColors.green),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.green,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(24, color: AppColors.green),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: GoogleFonts.barlow(color: AppColors.muted, fontSize: 15),
        floatingLabelStyle: GoogleFonts.barlow(color: AppColors.green, fontWeight: FontWeight.w600),
        border: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.green, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.clay),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: const BorderSide(color: AppColors.clay, width: 1.6),
        ),
        errorStyle: GoogleFonts.barlow(color: AppColors.clay, fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.muted,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.green,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: AppColors.green, width: 1.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: GoogleFonts.barlow(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.green,
          minimumSize: const Size(48, 48),
          textStyle: GoogleFonts.barlow(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.green,
        disabledColor: AppColors.border,
        checkmarkColor: AppColors.white,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        // El color del texto cambia con la selección (FilterChip y ChoiceChip).
        labelStyle: GoogleFonts.barlow(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected) ? AppColors.white : AppColors.graphite,
          ),
        ),
        secondaryLabelStyle: GoogleFonts.barlow(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.white),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.graphite,
          selectedBackgroundColor: AppColors.green,
          selectedForegroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(0, 48),
          textStyle: GoogleFonts.barlow(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.greenDark,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        sizeConstraints: const BoxConstraints.tightFor(width: 60, height: 60),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.green,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.barlow(fontWeight: FontWeight.w700, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.barlow(fontWeight: FontWeight.w500, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.graphite,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.barlow(color: AppColors.white, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.ivory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: display(24, color: AppColors.green),
        contentTextStyle: GoogleFonts.barlow(fontSize: 15, color: AppColors.graphite),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.lime : AppColors.white,
        ),
        trackColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.green : AppColors.border,
        ),
        trackOutlineColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.green : AppColors.muted,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green),
      dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
      listTileTheme: const ListTileThemeData(iconColor: AppColors.green),
    );
  }
}
