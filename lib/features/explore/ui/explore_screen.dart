import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #7 (Mạnh). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: const ComingSoon(title: 'Explore', issue: 7),
    );
  }
}
