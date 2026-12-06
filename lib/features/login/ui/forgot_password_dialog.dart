import 'package:flutter/material.dart';

/// Issue #9 (Huy). Popup quên mật khẩu, mở từ nút "Forgot Password?" ở login_screen.dart.
Future<void> showForgotPasswordDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Quên mật khẩu'),
      content: const Text('Đang làm ở issue #9'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    ),
  );
}
