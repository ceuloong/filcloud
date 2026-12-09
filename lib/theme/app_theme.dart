import 'package:flutter/material.dart';

/// 全应用共用的浅色视觉规范。页面只引用这里的颜色和字号，避免各页各写一套蓝。
abstract final class AppColors {
  static const primary = Color(0xFF0071E3);
  static const pageBackground = Color(0xFFF2F2F7);
  static const card = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1C1C1E);
  static const textSecondary = Color(0xFF6E6E73);
  static const positive = Color(0xFF248A3D);
  static const negative = Color(0xFFD70015);
  static const divider = Color(0xFFE5E5EA);
  static const iconBadge = Color(0xFFE8F1FC);
}

abstract final class AppMetrics {
  static const radius = 16.0;
  static const tabContentHeight = 56.0;
  static const pageHorizontal = 16.0;
}

abstract final class AppStyles {
  static const section = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const metric = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.1,
  );

  static const unit = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  static const body = TextStyle(
    fontSize: 17,
    color: AppColors.textPrimary,
  );

  static const caption = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,
  );
}

abstract final class AppDecorations {
  static const card = BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.all(Radius.circular(AppMetrics.radius)),
    boxShadow: [
      BoxShadow(
        color: Color(0x14000000),
        offset: Offset(0, 1),
        blurRadius: 8,
      ),
    ],
  );

  static const hero = BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.all(Radius.circular(AppMetrics.radius)),
    boxShadow: [
      BoxShadow(
        color: Color(0x1A000000),
        offset: Offset(0, 2),
        blurRadius: 8,
      ),
    ],
  );
}

/// 带底部导航的页面留白。底部 = 安全区 + 底栏高度，避免内容被挡住。
abstract final class AppInsets {
  static double tabBarHeight(BuildContext context) =>
      AppMetrics.tabContentHeight + MediaQuery.paddingOf(context).bottom;

  static EdgeInsets tabPage(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(
      AppMetrics.pageHorizontal,
      padding.top + 8,
      AppMetrics.pageHorizontal,
      tabBarHeight(context) + 12,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      surface: AppColors.card,
      error: AppColors.negative,
      onError: Colors.white,
    );

    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.pageBackground,
      dividerColor: AppColors.divider,
      splashFactory: InkSparkle.splashFactory,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pageBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleLarge: AppStyles.section,
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: AppStyles.body,
        bodyMedium: TextStyle(fontSize: 15, color: AppColors.textPrimary),
        bodySmall: AppStyles.caption,
        labelLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        labelSmall: TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          disabledForegroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.primary),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppMetrics.radius)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.pageBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppMetrics.radius)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        floatingLabelStyle: TextStyle(color: AppColors.primary, fontSize: 15),
      ),
    );
  }
}
