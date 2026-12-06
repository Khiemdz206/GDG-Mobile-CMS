import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #13 (Tuấn làm phần tạo, Lâm dùng lại màn này để sửa và xoá). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class EventFormScreen extends StatelessWidget {
  const EventFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New event')),
      body: const ComingSoon(title: 'New event', issue: 13),
    );
  }
}
