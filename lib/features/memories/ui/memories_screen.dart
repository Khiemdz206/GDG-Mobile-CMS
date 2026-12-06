import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #10 (Minh). Tab Memories: lưới ảnh 3 cột, đọc từ data/fake_memories.dart.
/// Màn này nằm trong tab giữa của HomeScreen nên không có AppBar riêng.
class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoon(title: 'Memories', issue: 10);
  }
}
