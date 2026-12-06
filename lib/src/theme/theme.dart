import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'text_theme.dart';
import 'etbaly_colors.dart';
import 'color_schemes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Custom theme extension for spacing and other design tokens
/// Enhanced design tokens matching web version (--radius-sm: 10px, --radius-md: 16px, --radius-lg: 24px, --radius-xl: 36px)
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  AppDesignTokens({
    required this.paddingSmall,
    required this.paddingMedium,
    required this.paddingLarge,
    required this.borderRadiusSmall,
    required this.borderRadiusMedium,
    required this.borderRadiusLarge,
    required this.borderRadiusXLarge,
    required this.cardElevation,
    required this.transitionDuration,
    required this.transitionCurve,
  });

  final double paddingSmall;
  final double paddingMedium;
  final double paddingLarge;
  final double borderRadiusSmall; // 10px (web: --radius-sm)
  final double borderRadiusMedium; // 16px (web: --radius-md)
  final double borderRadiusLarge; // 24px (web: --radius-lg)
  final double borderRadiusXLarge; // 36px (web: --radius-xl)
  final double cardElevation;
  final Duration transitionDuration;
  final Curve transitionCurve;

  static final fallback = AppDesignTokens(
    paddingSmall: 8,
    paddingMedium: 16,
    paddingLarge: 24,
    borderRadiusSmall: 10,
    borderRadiusMedium: 16,
    borderRadiusLarge: 24,
    borderRadiusXLarge: 36,
    cardElevation: 0,
    transitionDuration: const Duration(milliseconds: 300),
    transitionCurve: Curves.easeInOutCubic,
  );

  @override
  ThemeExtension<AppDesignTokens> copyWith({
    double? paddingSmall,
    double? paddingMedium,
    double? paddingLarge,
    double? borderRadiusSmall,
    double? borderRadiusMedium,
    double? borderRadiusLarge,
    double? borderRadiusXLarge,
    double? cardElevation,
    Duration? transitionDuration,
    Curve? transitionCurve,
  }) {
    return AppDesignTokens(
      paddingSmall: paddingSmall ?? this.paddingSmall,
      paddingMedium: paddingMedium ?? this.paddingMedium,
      paddingLarge: paddingLarge ?? this.paddingLarge,
      borderRadiusSmall: borderRadiusSmall ?? this.borderRadiusSmall,
      borderRadiusMedium: borderRadiusMedium ?? this.borderRadiusMedium,
      borderRadiusLarge: borderRadiusLarge ?? this.borderRadiusLarge,
      borderRadiusXLarge: borderRadiusXLarge ?? this.borderRadiusXLarge,
      cardElevation: cardElevation ?? this.cardElevation,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      transitionCurve: transitionCurve ?? this.transitionCurve,
    );
  }

  @override
  ThemeExtension<AppDesignTokens> lerp(
    covariant ThemeExtension<AppDesignTokens>? other,
    double t,
  ) {
    if (other is! AppDesignTokens) return this;
    return AppDesignTokens(
      paddingSmall: lerpDouble(paddingSmall, other.paddingSmall, t)!,
      paddingMedium: lerpDouble(paddingMedium, other.paddingMedium, t)!,
      paddingLarge: lerpDouble(paddingLarge, other.paddingLarge, t)!,
      borderRadiusSmall:
          lerpDouble(borderRadiusSmall, other.borderRadiusSmall, t)!,
      borderRadiusMedium:
          lerpDouble(borderRadiusMedium, other.borderRadiusMedium, t)!,
      borderRadiusLarge:
          lerpDouble(borderRadiusLarge, other.borderRadiusLarge, t)!,
      borderRadiusXLarge:
          lerpDouble(borderRadiusXLarge, other.borderRadiusXLarge, t)!,
      cardElevation: lerpDouble(cardElevation, other.cardElevation, t)!,
      transitionDuration:
          t < 0.5 ? transitionDuration : other.transitionDuration,
      transitionCurve: t < 0.5 ? transitionCurve : other.transitionCurve,
    );
  }

  static double? lerpDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    a ??= 0.0;
    b ??= 0.0;
    return a + (b - a) * t;
  }
}

ThemeData _buildTheme(
    ColorScheme colorScheme, EtbalyColorsExtension etbalyColors,
    [Locale? locale]) {
  final textTheme = buildTextTheme(locale);
  final appPalette = colorScheme.brightness == Brightness.dark
      ? AppPalettes.dark
      : AppPalettes.light;

  return ThemeData(
    useMaterial3: true,
    // Keep the same native iOS-style route transition on both mobile platforms.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    primaryColor: etbalyColors.primary,
    colorScheme: colorScheme.copyWith(
      primary: etbalyColors.primary,
      primaryContainer: etbalyColors.primaryDark,
      onPrimary: Colors.white,
      onPrimaryContainer: etbalyColors.primaryLight,
      secondary: etbalyColors.gold,
      secondaryContainer: etbalyColors.goldDark,
      onSecondary: Colors.black,
      onSecondaryContainer: etbalyColors.goldLight,
    ),
    textTheme: textTheme,
    extensions: [
      etbalyColors,
      AppDesignTokens.fallback,
      appPalette,
    ],

    // --- Basic Elements ---
    scaffoldBackgroundColor: colorScheme.surface,
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1.r,
      space: 1.r,
    ),
    iconTheme: IconThemeData(
      color: colorScheme.onSurface,
      size: 24.sp,
    ),

    // --- Widget Themes ---

    // App Bar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: Size(88.w, 48.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        elevation: 0,
      ).copyWith(
        elevation: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) return 2;
          return 0;
        }),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(88.w, 48.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(88.w, 48.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        side: BorderSide(color: colorScheme.outline, width: 1.5.w),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: Size(88.w, 40.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: AppDesignTokens.fallback.cardElevation,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colorScheme.outlineVariant, width: 1.w),
        borderRadius: BorderRadius.circular(16.r),
      ),
      color: colorScheme.surfaceContainerLow,
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: colorScheme.primary, width: 2.w),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: colorScheme.error),
      ),
      floatingLabelStyle: TextStyle(color: colorScheme.primary),
      labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
      hintStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
    ),

    // Navigation Bar Theme
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
      elevation: 8,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 80.h,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelSmall?.copyWith(
              color: colorScheme.primary, fontWeight: FontWeight.bold);
        }
        return textTheme.labelSmall
            ?.copyWith(color: colorScheme.onSurfaceVariant);
      }),
    ),

    // Navigation Rail Theme
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
      labelType: NavigationRailLabelType.all,
      unselectedLabelTextStyle:
          textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
      selectedLabelTextStyle: textTheme.labelSmall
          ?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
    ),

    // Tab Bar Theme
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorColor: colorScheme.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
      unselectedLabelStyle: textTheme.titleSmall,
    ),

    // Floating Action Button Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimaryContainer,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
    ),

    // Chip Theme
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: etbalyColors.borderColor),
      backgroundColor: etbalyColors.bgCard,
      secondarySelectedColor: const Color(0xfff5d78a),
      checkmarkColor: const Color(0xff342709),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      labelStyle: textTheme.labelLarge?.copyWith(color: etbalyColors.textMain),
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: const Color(0xff342709), fontWeight: FontWeight.w700),
    ),

    // List Tile Theme
    listTileTheme: ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      visualDensity: VisualDensity.comfortable,
      titleTextStyle:
          textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle:
          textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
    ),

    // Switch Theme
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primaryContainer;
        }
        return colorScheme.surfaceContainerHighest;
      }),
    ),

    // SnackBar Theme
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      elevation: 4,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle:
          textTheme.bodyMedium?.copyWith(color: colorScheme.onInverseSurface),
    ),

    // Dialog Theme
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      elevation: 0,
      backgroundColor: colorScheme.surface,
      titleTextStyle:
          textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      contentTextStyle: textTheme.bodyMedium,
    ),

    // Bottom Sheet Theme
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: true,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28.r),
        ),
      ),
    ),

    // Search Bar Theme
    searchBarTheme: SearchBarThemeData(
      elevation: WidgetStateProperty.all(0),
      backgroundColor: WidgetStateProperty.all(colorScheme.surfaceContainerLow),
      shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r))),
      padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: 16.w)),
      hintStyle: WidgetStateProperty.all(
          textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant)),
    ),

    // Badge Theme
    badgeTheme: BadgeThemeData(
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      textStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
    ),

    // Segmented Button Theme
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: etbalyColors.bgCard,
        foregroundColor: etbalyColors.textMain,
        selectedBackgroundColor: etbalyColors.bgSubtle,
        selectedForegroundColor: colorScheme.brightness == Brightness.dark
            ? etbalyColors.primaryLight
            : etbalyColors.primaryDark,
        side: BorderSide(color: etbalyColors.borderColor),
      ),
    ),

    // Tooltip Theme
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8.r),
      ),
      textStyle:
          textTheme.labelSmall?.copyWith(color: colorScheme.onInverseSurface),
    ),
  );
}

ThemeData buildLightTheme({String? primaryColorHex, Locale? locale}) {
  // Always use Etbaly purple #6f3ff5 as seed, ignore passed value
  const seed = Color(0xFF6f3ff5);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
  );
  return _buildTheme(colorScheme, EtbalyLightPalette.colors, locale);
}

ThemeData buildDarkTheme({String? primaryColorHex, Locale? locale}) {
  // Always use Etbaly purple #6f3ff5 as seed, ignore passed value
  const seed = Color(0xFF6f3ff5);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.dark,
  );
  return _buildTheme(colorScheme, EtbalyDarkPalette.colors, locale);
}

CupertinoThemeData buildCupertinoTheme({String? primaryColorHex}) {
  // Always use Etbaly purple #6f3ff5
  const seed = Color(0xFF6f3ff5);

  return CupertinoThemeData(
    applyThemeToAll: true,
    primaryColor: seed,
    primaryContrastingColor: CupertinoColors.white,
    brightness: null, // Allow system-wide dark mode support
    scaffoldBackgroundColor: CupertinoColors.systemBackground,
    barBackgroundColor: CupertinoColors.systemGrey6,
    textTheme: CupertinoTextThemeData(
      primaryColor: seed,
      textStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 17.sp,
        letterSpacing: -0.41,
      ),
      actionTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        color: seed,
        fontSize: 17.sp,
        fontWeight: FontWeight.w400,
      ),
      navTitleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w600,
        fontSize: 17.sp,
        letterSpacing: -0.41,
      ),
      navLargeTitleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.bold,
        fontSize: 34.sp,
        letterSpacing: 0.41,
      ),
      tabLabelTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 10.sp,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.24,
      ),
      pickerTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 21.sp,
        letterSpacing: -0.41,
      ),
      dateTimePickerTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 21.sp,
        letterSpacing: -0.41,
      ),
    ),
  );
}
