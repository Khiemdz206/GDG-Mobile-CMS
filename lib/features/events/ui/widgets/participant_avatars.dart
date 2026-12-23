import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';

/// Event chỉ có số lượng, dùng avatar chữ cái mẫu trong sprint này.
class ParticipantAvatars extends StatelessWidget {
  const ParticipantAvatars({
    super.key,
    required this.count,
    required this.joined,
  });
  final int count;
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final visible = count.clamp(1, fakeParticipantInitials.length);
    return ExcludeSemantics(
      child: SizedBox(
        width: 28 + 20.0 * (visible - 1),
        height: 28,
        child: Stack(
          children: [
            for (int i = 0; i < visible; i++)
              Positioned(
                left: i * 20.0,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.pageColors[i % 4].withValues(
                      alpha: 0.22,
                    ),
                    child: joined && i == visible - 1
                        ? const Icon(Icons.person, size: 17)
                        : Text(
                            fakeParticipantInitials[i],
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
