import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';

/// Nội dung tạm cho màn chưa làm. Người nhận issue xoá widget này khi dựng màn thật.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.title, required this.issue});

  final String title;
  final int issue;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          '$title\nĐang làm ở issue #$issue',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: AppColors.grey),
        ),
      ),
    );
  }
}
