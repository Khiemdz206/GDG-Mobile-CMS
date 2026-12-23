import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/events/ui/widgets/participant_avatars.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';

/// Giai đoạn 1 chỉ tra cứu theo id trong danh sách mẫu.
/// Màn danh sách cũ vẫn truyền kết quả Event.toViewData().
Map<String, dynamic>? resolveEventDetail(String? id, Object? extra) {
  if (id == null && extra is Event) return extra.toViewData();
  if (id == null &&
      extra is Map<String, dynamic> &&
      extra['title'] is String &&
      (extra['title'] as String).trim().isNotEmpty) {
    return extra;
  }
  final key = id ?? (extra is Map ? extra['id'] : extra);
  for (final event in fakeEvents) {
    if (event.id == key) return event.toViewData();
  }
  return null;
}

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.data,
    required this.onClose,
  });
  final Map<String, dynamic>? data;
  final VoidCallback onClose;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen>
    with SingleTickerProviderStateMixin {
  late final _slide = BottomSheet.createAnimationController(this)..value = 1;
  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  // Nút + trên thẻ cuộc họp mở thẳng trạng thái đã tham gia.
  late bool joined = widget.data?['joined'] == true;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: const SizedBox.expand(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(_slide),
                child: BottomSheet(
                  animationController: _slide,
                  onClosing: widget.onClose,
                  showDragHandle: false,
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.light
                      ? AppColors.white
                      : Theme.of(context).colorScheme.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  constraints: const BoxConstraints(maxWidth: 520),
                  builder: (context) => SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          label: 'Đóng',
                          button: true,
                          child: InkWell(
                            onTap: widget.onClose,
                            child: SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: Center(
                                child: Container(
                                  width: 100,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGrey,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 4, 16, 36),
                            child: data == null
                                ? Column(
                                    children: [
                                      const Text('Không tìm thấy sự kiện'),
                                      TextButton(
                                        onPressed: widget.onClose,
                                        child: const Text('Quay lại'),
                                      ),
                                    ],
                                  )
                                : details(context, data),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget details(BuildContext context, Map<String, dynamic> data) {
    final text = Theme.of(context).textTheme;
    String field(String key, String fallback) {
      final value = data[key]?.toString().trim() ?? '';
      return value.isEmpty ? fallback : value;
    }

    final initial = int.tryParse(field('vote', '0')) ?? 0;
    final count = (initial < 0 ? 0 : initial) + (joined ? 1 : 0);
    final time = field('time', 'Chưa có lịch').split(' lúc ');
    final title = field('title', 'Sự kiện chưa đặt tên');
    final kind = fakeEventTypes[data['id']] ?? field('type', 'Sự kiện');
    const divider = Divider(
      indent: 26,
      endIndent: 34,
      height: 48,
      color: AppColors.lightGrey,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, size: 10, color: AppColors.blue),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kind,
                    style: text.bodySmall?.copyWith(color: AppColors.grey),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: joined ? 'Huỷ tham gia' : 'Tham gia',
              color: AppColors.primary,
              iconSize: 30,
              icon: Icon(
                joined ? Icons.check_box_outlined : Icons.add_box_outlined,
              ),
              onPressed: () => setState(() => joined = !joined),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              if (count > 0) ParticipantAvatars(count: count, joined: joined),
              Text(
                '$count người tham gia',
                style: text.bodySmall,
                semanticsLabel: '$count người tham gia',
              ),
            ],
          ),
        ),
        divider,
        info(Icons.calendar_today_outlined, time.first),
        info(Icons.schedule, time.length > 1 ? time.last : 'Chưa có giờ'),
        info(Icons.location_on_outlined, field('location', 'Chưa có địa điểm')),
        info(Icons.description_outlined, field('description', 'Chưa có mô tả')),
        info(
          Icons.notifications_none,
          'Reminder',
          trailing: const Tooltip(
            message: 'Chưa hỗ trợ nhắc lịch',
            child: Switch(value: false, onChanged: null),
          ),
        ),
        divider,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notes:',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const TextField(
                minLines: 5,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Ghi chú tạm thời',
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGrey),
                    borderRadius: BorderRadius.zero,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget info(IconData icon, String value, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    child: Row(
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ),
        if (trailing != null) trailing,
      ],
    ),
  );
}
