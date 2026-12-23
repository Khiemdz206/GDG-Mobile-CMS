import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/events/data/event.dart';

/// Thứ tự màu chấm sự kiện dùng chung giữa lịch và danh sách buổi trong ngày.
const List<Color> eventDotColors = <Color>[
  AppColors.red,
  AppColors.yellow,
  AppColors.primary,
  AppColors.blue,
  AppColors.grey,
];

/// Lấy màu chấm theo vị trí sự kiện trong ngày.
Color eventDotColor(int index) => eventDotColors[index % eventDotColors.length];

/// Kiểm tra hai thời điểm có nằm cùng ngày dương lịch không.
///
/// Không gọi `.toLocal()` lên [calendarDay] vì `TableCalendar` tạo các ô ngày
/// dưới dạng `DateTime.utc(year, month, day)`.
bool isSameCalendarDay(DateTime eventLocalTime, DateTime calendarDay) {
  return eventLocalTime.year == calendarDay.year &&
      eventLocalTime.month == calendarDay.month &&
      eventLocalTime.day == calendarDay.day;
}

/// Lọc các sự kiện diễn ra trong [day] và sắp xếp tăng dần theo giờ bắt đầu.
List<Event> eventsForDay(List<Event> events, DateTime day) {
  final List<Event> matched = events.where((Event event) {
    final DateTime? start = event.startAt;
    if (start == null) return false;
    return isSameCalendarDay(start.toLocal(), day);
  }).toList();

  matched.sort((Event a, Event b) => a.startAt!.compareTo(b.startAt!));
  return matched;
}

/// Định dạng giờ bắt đầu dạng `09h00` theo thiết kế Figma.
String formatEventTime(DateTime? startAt) {
  if (startAt == null) return '--h--';
  final DateTime local = startAt.toLocal();
  final String hour = local.hour.toString().padLeft(2, '0');
  final String minute = local.minute.toString().padLeft(2, '0');
  return '${hour}h$minute';
}

/// Issue #4 (Tuấn). Danh sách sự kiện của ngày được chọn, đặt dưới lịch ở homepage.dart.
/// Lấy dữ liệu từ lib/features/events/data/fake_events.dart.
///
/// Khi có tối đa 3 sự kiện, danh sách co gọn theo nội dung; khi có từ 4 sự kiện
/// trở lên, danh sách giới hạn chiều cao và cuộn bên trong khung lịch.
class DayEventsList extends StatefulWidget {
  const DayEventsList({
    super.key,
    required this.selectedDay,
    required this.events,
    this.onEventTap,
  });

  /// Số sự kiện tối đa hiển thị không cần cuộn bên trong khung.
  static const int maxUnscrolledItems = 3;

  /// Chiều cao tối đa của vùng danh sách khi có nhiều hơn 3 sự kiện.
  static const double maxListHeight = 256;

  final DateTime selectedDay;
  final List<Event> events;
  final ValueChanged<Event>? onEventTap;

  @override
  State<DayEventsList> createState() => _DayEventsListState();
}

class _DayEventsListState extends State<DayEventsList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant DayEventsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameCalendarDay(oldWidget.selectedDay, widget.selectedDay) &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_note_outlined,
              size: 18,
              color: AppColors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              'Không có sự kiện ngày ${widget.selectedDay.day}/${widget.selectedDay.month}',
              style: AppTextStyles.subtitle2.copyWith(color: AppColors.grey),
            ),
          ],
        ),
      );
    }

    final bool shouldScroll =
        widget.events.length > DayEventsList.maxUnscrolledItems;

    final Widget listView = ListView.separated(
      controller: _scrollController,
      primary: false,
      shrinkWrap: true,
      physics: shouldScroll
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      itemCount: widget.events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final Event event = widget.events[index];
        return _DayEventTile(
          event: event,
          dotColor: eventDotColor(index),
          onTap: widget.onEventTap == null
              ? null
              : () => widget.onEventTap!(event),
        );
      },
    );

    if (!shouldScroll) {
      return listView;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: DayEventsList.maxListHeight),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: listView,
      ),
    );
  }
}

class _DayEventTile extends StatelessWidget {
  const _DayEventTile({
    required this.event,
    required this.dotColor,
    this.onTap,
  });

  final Event event;
  final Color dotColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String title = event.title.trim().isEmpty
        ? 'Sự kiện chưa đặt tên'
        : event.title.trim();
    final String presenter = event.authorName.trim().isEmpty
        ? 'Ban tổ chức'
        : event.authorName.trim();
    final String location = event.location.trim();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black87, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    formatEventTime(event.startAt),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title3.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.only(right: 12),
                  color: AppColors.lightGrey,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title2.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Presenter: $presenter',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.subtitle2.copyWith(
                                color: AppColors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (location.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: AppColors.grey,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.subtitle3.copyWith(
                                  color: AppColors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
