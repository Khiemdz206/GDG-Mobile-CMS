import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #18 (Kiên). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class PostMemoryScreen extends StatelessWidget {
  const PostMemoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New memory')),
      body: const ComingSoon(title: 'New memory', issue: 18),
    );
  }
}
