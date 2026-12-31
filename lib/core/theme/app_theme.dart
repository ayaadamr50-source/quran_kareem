import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary Islamic Emerald & Antique Gold palette
  static const Color emerald = Color(0xFF0F5C4D);
  static const Color emeraldDeep = Color(0xFF093B31);
  static const Color emeraldLight = Color(0xFF1A7A67);
  static const Color emeraldSoft = Color(0xFFE3F0EC);

  static const Color gold = Color(0xFFC49A45);
  static const Color goldLight = Color(0xFFE3C987);
  static const Color goldSoft = Color(0xFFF6EFE0);

  // Light parchment surfaces
  static const Color lightBg = Color(0xFFF8F5EE);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE7E0D0);
  static const Color lightText = Color(0xFF182420);
  static const Color lightMuted = Color(0xFF61706B);
  static const Color bg = lightBg;
  static const Color surface = lightCard;
  static const Color textPrimary = lightText;
  static const Color textSecondary = lightMuted;
  static const Color textMuted = lightMuted;

  // Serene emerald-night dark surfaces
  static const Color darkBg = Color(0xFF0C1513);
  static const Color darkCard = Color(0xFF13221E);
  static const Color darkCardAlt = Color(0xFF192C27);
  static const Color darkBorder = Color(0xFF233B34);
  static const Color darkText = Color(0xFFF2EFE8);
  static const Color darkMuted = Color(0xFF9FB0AA);

  static const Color danger = Color(0xFFB9433F);
  static const Color success = Color(0xFF1E7E5A);
}

class AppTheme {
  static TextTheme _buildTextTheme(TextTheme base, Color textColor, Color mutedColor) {
    return GoogleFonts.cairoTextTheme(base).copyWith(
      displayLarge: GoogleFonts.amiri(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textColor,
        height: 1.4,
      ),
      displayMedium: GoogleFonts.amiri(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: textColor,
        height: 1.4,
      ),
      headlineSmall: GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textColor,
        height: 1.35,
      ),
      titleLarge: GoogleFonts.cairo(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleMedium: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleSmall: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.cairo(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
      bodySmall: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
    );
  }

  static ThemeData lightTheme() {
    final base = ThemeData.light(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.emeraldDeep,
      surface: AppColors.lightCard,
      onSurface: AppColors.lightText,
      error: AppColors.danger,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      textTheme: _buildTextTheme(base.textTheme, AppColors.lightText, AppColors.lightMuted),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: GoogleFonts.amiri(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.emeraldDeep,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      dividerColor: AppColors.lightBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        hintStyle: GoogleFonts.cairo(color: AppColors.lightMuted, fontSize: 14),
        prefixIconColor: AppColors.emerald,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightCard,
        selectedColor: AppColors.emerald,
        labelStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600),
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightCard,
        indicatorColor: AppColors.emeraldSoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.cairo(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.emerald : AppColors.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.emerald : AppColors.lightMuted,
            size: 23,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.emeraldDeep,
        contentTextStyle: GoogleFonts.cairo(color: Colors.white, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.dark,
      primary: const Color(0xFF39A38D),
      onPrimary: AppColors.darkBg,
      secondary: AppColors.goldLight,
      onSecondary: AppColors.darkBg,
      surface: AppColors.darkCard,
      onSurface: AppColors.darkText,
      error: const Color(0xFFE06D69),
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: _buildTextTheme(base.textTheme, AppColors.darkText, AppColors.darkMuted),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: GoogleFonts.amiri(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.goldLight,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      dividerColor: AppColors.darkBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        hintStyle: GoogleFonts.cairo(color: AppColors.darkMuted, fontSize: 14),
        prefixIconColor: AppColors.goldLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF39A38D), width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkCard,
        selectedColor: const Color(0xFF1F7A68),
        labelStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        indicatorColor: AppColors.darkCardAlt,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.cairo(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.goldLight : AppColors.darkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? AppColors.goldLight : AppColors.darkMuted,
            size: 23,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkCardAlt,
        contentTextStyle: GoogleFonts.cairo(color: AppColors.darkText, fontSize: 13.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
