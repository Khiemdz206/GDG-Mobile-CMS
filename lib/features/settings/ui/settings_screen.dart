import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #22 (Mạnh). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const ComingSoon(title: 'Settings', issue: 22),
    );
  }
}
