import 'package:flutter/material.dart';
import 'package:gdgocms/core/widgets/coming_soon.dart';

/// Issue #5 (Lâm. Xong thì đổi route /events sang màn này và xoá upcoming_events_screen.dart). Dựng màn theo Figma tại đây, widget nhỏ để trong ui/widgets/.
class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meetings')),
      body: const ComingSoon(title: 'Meetings', issue: 5),
    );
  }
}
