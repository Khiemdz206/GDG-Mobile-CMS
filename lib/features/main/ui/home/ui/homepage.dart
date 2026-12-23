import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/events/data/event.dart';
import 'package:gdgocms/features/events/data/fake_events.dart';
import 'package:gdgocms/features/main/ui/home/ui/widgets/day_events_list.dart';
import 'package:gdgocms/features/main/ui/home/ui/widgets/home_menu_section.dart';

/// homepage.dart
/// Layer: Presentation
/// Feature: Main | Home
/// Description: Trang chủ hiển thị lịch sự kiện (có chấm sự kiện), danh sách buổi
/// trong ngày được chọn và các nút điều hướng nhanh theo thiết kế Figma.

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.events, this.initialFocusDay});

  /// Danh sách sự kiện hiển thị trên lịch; mặc định dùng [fakeEvents].
  final List<Event>? events;

  /// Ngày khởi đầu được chọn trên lịch; mặc định là hôm nay.
  final DateTime? initialFocusDay;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static final DateTime _firstDay = DateTime.utc(2020, 1, 1);
  static final DateTime _lastDay = DateTime.utc(2030, 12, 31);
  static const double _weekColumnWidth = 38;
  static const double _dowHeight = 28;
  static const int _maxMarkerDots = 5;

  late DateTime _focusDay;
  late DateTime _selectDay;

  List<Event> get _events => widget.events ?? fakeEvents;

  @override
  void initState() {
    super.initState();
    _focusDay = widget.initialFocusDay ?? DateTime.now();
    _selectDay = _focusDay;
  }

  void _shiftMonth(int monthDelta) {
    final DateTime candidate = DateTime(
      _focusDay.year,
      _focusDay.month + monthDelta,
      1,
    );
    if (candidate.isBefore(_firstDay) || candidate.isAfter(_lastDay)) {
      return;
    }
    setState(() {
      _focusDay = candidate;
    });
  }

  String _monthTitle(DateTime date) {
    final int currentYear = (widget.initialFocusDay ?? DateTime.now()).year;
    if (date.year == currentYear) {
      return DateFormat.MMMM().format(date);
    }
    return DateFormat('MMMM yyyy').format(date);
  }

  void _openEventDetail(Event event) {
    context.push(AppRoutes.eventDetail, extra: event.toViewData());
  }

  @override
  Widget build(BuildContext context) {
    final List<Event> dayEvents = eventsForDay(_events, _selectDay);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        title: GestureDetector(
          onTap: () => context.go(AppRoutes.home),
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Image.asset('assets/images/gdgsc_new.png', height: 30),
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications,
                  color: AppColors.grey,
                  size: 28,
                ),
                onPressed: () {
                  // TODO: Xử lý mở màn hình thông báo.
                },
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          children: [
            _buildMonthHeader(),
            const SizedBox(height: 8),
            _buildCalendarCard(dayEvents),
            const SizedBox(height: 22),
            const HomeMenuSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => _shiftMonth(-1),
          tooltip: 'Tháng trước',
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: AppColors.grey,
          ),
        ),
        Expanded(
          child: Text(
            _monthTitle(_focusDay),
            textAlign: TextAlign.center,
            style: AppTextStyles.h3Variant.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.grey,
            ),
          ),
        ),
        IconButton(
          onPressed: () => _shiftMonth(1),
          tooltip: 'Tháng sau',
          icon: const Icon(
            Icons.arrow_forward_ios,
            size: 18,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard(List<Event> dayEvents) {
    final String monthBadge = _focusDay.month.toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black87, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
            child: Stack(
              children: [
                TableCalendar<Event>(
                  firstDay: _firstDay,
                  lastDay: _lastDay,
                  focusedDay: _focusDay,
                  headerVisible: false,
                  weekNumbersVisible: true,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  daysOfWeekHeight: _dowHeight,
                  rowHeight: 48,
                  availableGestures: AvailableGestures.horizontalSwipe,
                  selectedDayPredicate: (DateTime day) =>
                      isSameDay(_selectDay, day),
                  eventLoader: (DateTime day) => eventsForDay(_events, day),
                  onDaySelected: (DateTime selectedDay, DateTime focusedDay) {
                    setState(() {
                      _selectDay = selectedDay;
                      _focusDay = focusedDay;
                    });
                  },
                  onPageChanged: (DateTime focusedDay) {
                    setState(() {
                      _focusDay = focusedDay;
                    });
                  },
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: AppTextStyles.title3.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey,
                    ),
                    weekendStyle: AppTextStyles.title3.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.blue,
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    cellMargin: const EdgeInsets.fromLTRB(4, 4, 4, 14),
                    defaultTextStyle: AppTextStyles.title3.copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    weekendTextStyle: AppTextStyles.title3.copyWith(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                    outsideTextStyle: AppTextStyles.title3.copyWith(
                      color: AppColors.lightGrey,
                      fontWeight: FontWeight.w400,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: AppColors.blue,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: AppTextStyles.title3.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.blue.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: AppTextStyles.title3.copyWith(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  calendarBuilders: CalendarBuilders<Event>(
                    weekNumberBuilder: (BuildContext context, int weekNumber) {
                      return SizedBox(
                        width: _weekColumnWidth,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$weekNumber',
                                style: AppTextStyles.title3.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    markerBuilder:
                        (
                          BuildContext context,
                          DateTime day,
                          List<Event> events,
                        ) {
                          if (events.isEmpty) return null;
                          final int dotCount = events.length > _maxMarkerDots
                              ? _maxMarkerDots
                              : events.length;
                          return Positioned(
                            bottom: 3,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (int i = 0; i < dotCount; i++)
                                  Container(
                                    width: 5,
                                    height: 5,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: eventDotColor(i),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  width: _weekColumnWidth,
                  height: _dowHeight,
                  child: Center(
                    child: Text(
                      monthBadge,
                      style: AppTextStyles.title3.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Colors.black54),
          DayEventsList(
            selectedDay: _selectDay,
            events: dayEvents,
            onEventTap: _openEventDetail,
          ),
        ],
      ),
    );
  }
}
