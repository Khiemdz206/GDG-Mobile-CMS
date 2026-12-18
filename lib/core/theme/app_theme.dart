import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';

/// app_theme.dart
/// Quản lý cấu hình ThemeData cho chế độ sáng (Light) và tối (Dark).

/// Biến toàn cục trạng thái Dark Mode (true: tối, false: sáng).
final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(true); // Ban đầu là chế độ sáng.

class CMSAppTheme {
  CMSAppTheme._();

  /// Theme giao diện Sáng (Light Theme)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
      ),

      /// [inputDecorationTheme] quy định hình dáng đồng nhất cho các ô nhập liệu (TextField).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        hintStyle: AppTextStyles.subtitle2,
      ),

      /// [textTheme] tích hợp Google Fonts (Inter) và ánh xạ các style từ [AppTextStyles].
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        titleMedium: AppTextStyles.title2,
        bodyLarge: AppTextStyles.subtitle1,
        labelLarge: AppTextStyles.body1,
      ),

      /// [elevatedButtonTheme] định nghĩa giao diện mặc định cho các nút bấm chính.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.black,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.darkprimary,
        primary: AppColors.darkprimary,
      ),

      /// [inputDecorationTheme] quy định hình dáng đồng nhất cho các ô nhập liệu (TextField).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF6A6A6A),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.white, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkprimary, width: 2),
        ),
        hintStyle: AppTextStyles.subtitle2.copyWith(color: Colors.white),
      ),

      /// [textTheme] tích hợp Google Fonts (Inter) và ánh xạ các style từ [AppTextStyles].
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        titleMedium: AppTextStyles.title2,
        bodyLarge: AppTextStyles.subtitle1,
        labelLarge: AppTextStyles.body1,
      ),

      /// [elevatedButtonTheme] định nghĩa giao diện mặc định cho các nút bấm chính.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkprimary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
