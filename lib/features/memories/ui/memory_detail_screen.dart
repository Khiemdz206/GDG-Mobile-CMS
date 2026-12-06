import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #11 (Minh làm ảnh lớn và cảm xúc, Quyền làm bình luận trong ui/widgets/comment_section.dart). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class MemoryDetailScreen extends StatelessWidget {
  const MemoryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Memory')),
      body: const ComingSoon(title: 'Memory', issue: 11),
    );
  }
}
