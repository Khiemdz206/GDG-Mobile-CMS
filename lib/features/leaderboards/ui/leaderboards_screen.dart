import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #20 (Mạnh). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class LeaderboardsScreen extends StatelessWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboards')),
      body: const ComingSoon(title: 'Leaderboards', issue: 20),
    );
  }
}
