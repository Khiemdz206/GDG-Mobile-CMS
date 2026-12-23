import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/features/login/ui/reset_password_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openScreen(WidgetTester tester) async {
    final router = AppRouter.createRouter(
      initialLocation: AppRoutes.resetPassword,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester,
    String password,
    String confirm,
  ) async {
    await tester.enterText(find.byType(TextField).at(0), password);
    await tester.enterText(find.byType(TextField).at(1), confirm);
    await tester.tap(find.text('Update password'));
    await tester.pump();
  }

  testWidgets('route /reset-password mở màn đặt mật khẩu mới', (tester) async {
    await openScreen(tester);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('báo lỗi khi bỏ trống', (tester) async {
    await openScreen(tester);
    await submit(tester, '', '');
    expect(find.text('Please fill in all fields.'), findsOneWidget);
  });

  testWidgets('báo lỗi khi mật khẩu dưới 6 ký tự', (tester) async {
    await openScreen(tester);
    await submit(tester, '123', '123');
    expect(
      find.text('Your password must have at least 6 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('báo lỗi khi nhập lại không khớp', (tester) async {
    await openScreen(tester);
    await submit(tester, '123456', '1234567');
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
