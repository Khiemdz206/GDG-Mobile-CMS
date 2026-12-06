import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #21 (Mạnh). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: const ComingSoon(title: 'Tools', issue: 21),
    );
  }
}
