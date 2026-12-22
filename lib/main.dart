import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/network/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:gdgocms/core/config/app_config.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';

/// main.dart
/// Layer: Root (Entry Point)
/// Description: Điểm khởi đầu của ứng dụng GDG CMS.
/// Thực hiện cấu hình hệ thống, kiểm tra trạng thái đăng nhập và thiết lập Theme chung.
/// Quản lý vòng đời khởi tạo và cấu hình [MaterialApp].

/// Hàm khởi chạy ứng dụng [main].
/// Thực hiện các tác vụ chuẩn bị:
/// 1. Khởi tạo binding cho Flutter Framework.
/// 2. Đọc cấu hình và kết nối Supabase (SDK tự khôi phục phiên đăng nhập đã lưu).
/// 3. Quyết định route khởi đầu dựa trên trạng thái đăng nhập.
Future<void> main() async {
  // Đảm bảo các dịch vụ của Flutter (như MethodChannel) đã sẵn sàng trước khi gọi async khác.
  WidgetsFlutterBinding.ensureInitialized();

  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on AppConfigException catch (error) {
    // Thiếu/sai cấu hình: hiện hướng dẫn thay vì crash màn hình trắng.
    runApp(_ConfigErrorApp(message: error.message));
    return;
  }

  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabaseKey,
  );

  // Điều hướng:
  // - Đã đăng nhập: chuyển thẳng vào Home.
  // - Chưa đăng nhập: hiển thị onboarding.
  final bool signedIn = Supabase.instance.client.auth.currentSession != null;
  final String initialLocation = signedIn
      ? AppRoutes.home
      : AppRoutes.onboarding;

  runApp(CMSApp(initialLocation: initialLocation));
}

class _ConfigErrorApp extends StatelessWidget {
  final String message;
  const _ConfigErrorApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(message, textAlign: TextAlign.center)),
          ),
        ),
      ),
    );
  }
}

/// [CMSApp] là Widget gốc cấu hình toàn bộ ứng dụng.
///
/// Tại đây thiết lập:
/// - [ThemeData]: Định nghĩa Style Guide (Màu sắc, Font chữ, Button Style).
/// - [initialLocation]: Xác định route hiển thị đầu tiên sau khi Splash kết thúc.
/// [CMSApp] là Widget gốc cấu hình toàn bộ ứng dụng.
class CMSApp extends StatefulWidget {
  /// Route đầu tiên được truyền vào từ hàm [main].
  final String initialLocation;

  const CMSApp({super.key, required this.initialLocation});

  @override
  State<CMSApp> createState() => _CMSAppState();
}

class _CMSAppState extends State<CMSApp> {
  late final GoRouter _router;
  final _authService = AuthService();
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter(initialLocation: widget.initialLocation);

    // Lắng nghe sự kiện khôi phục mật khẩu trên toàn bộ ứng dụng
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        _router.go(AppRoutes.resetPassword);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Google x HUST CMS',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,

      /// Cấu hình giao diện đồng bộ (Style Guide) dựa trên Core Layer.
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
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
        textTheme: GoogleFonts.interTextTheme().copyWith(
          displayLarge: AppTextStyles.h1,
          displayMedium: AppTextStyles.h2,
          displaySmall: AppTextStyles.h3,
          titleMedium: AppTextStyles.title2,
          bodyLarge: AppTextStyles.subtitle1,
          labelLarge: AppTextStyles.body1,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
        ),
      ),
    );
  }
}