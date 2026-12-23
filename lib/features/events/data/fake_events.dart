import 'package:gdgocms/features/events/data/event.dart';

/// Sự kiện giả cho giai đoạn 1, dùng chung cho #4, #5, #6 và #13.
/// Ngày tính theo hôm nay để lịch luôn có chấm. Cần thêm sự kiện thì thêm vào đây,
/// cần thêm trường cho Event thì báo nhóm trước (event.dart dùng chung).
final DateTime _today = DateTime(
  DateTime.now().year,
  DateTime.now().month,
  DateTime.now().day,
);

DateTime _at(int dayOffset, int hour) =>
    _today.add(Duration(days: dayOffset, hours: hour));

final List<Event> fakeEvents = [
  Event(
    id: 'fake-1',
    title: 'Flutter Workshop',
    description: 'Dựng màn hình đầu tiên với Flutter.',
    location: 'D3-301',
    startAt: _at(0, 9),
    authorName: 'Team Mobile',
    participantCount: 18,
  ),
  Event(
    id: 'fake-2',
    title: 'Họp team Mobile',
    description: 'Cập nhật tiến độ sprint.',
    location: 'Online (Google Meet)',
    startAt: _at(0, 20),
    authorName: 'Trưởng nhóm Mobile',
    participantCount: 8,
  ),
  Event(
    id: 'fake-3',
    title: 'Tech Talk: Supabase',
    description: 'Đăng nhập và database cho app di động.',
    location: 'Thư viện Tạ Quang Bửu',
    startAt: _at(2, 14),
    authorName: 'Team Backend',
    participantCount: 32,
  ),
  Event(
    id: 'fake-4',
    title: 'Bonding Noel',
    description: 'Giao lưu cuối năm của CLB.',
    location: '2nd floor – Alumni',
    startAt: _at(5, 18),
    authorName: 'Ban sự kiện',
    participantCount: 24,
  ),
  Event(
    id: 'fake-5',
    title: 'Họp ban chủ nhiệm',
    description: 'Lên kế hoạch học kỳ mới.',
    location: 'D9-102',
    startAt: _at(9, 19),
    authorName: 'Ban chủ nhiệm',
    participantCount: 6,
  ),
  Event(
    id: 'fake-6',
    title: 'Flutter Study Jam',
    description: 'Cùng thực hành Flutter qua Google Meet.',
    location: 'Google Meet',
    startAt: _at(12, 20),
    authorName: 'Team Mobile',
    participantCount: 12,
  ),
];

// shortcut: phân loại mẫu theo id, thay bằng kind/is_online khi nối Supabase.
const fakeMeetingIds = {'fake-2', 'fake-5'};
const fakeOnlineEventIds = {'fake-2', 'fake-6'};

final fakeUpcomingEvents = fakeEvents
    .where((event) => !fakeMeetingIds.contains(event.id))
    .toList();
final fakeUpcomingMeetings = fakeEvents
    .where((event) => fakeMeetingIds.contains(event.id))
    .toList();

/// Dữ liệu hiển thị tạm cho #6 trong khi Event chưa có loại buổi và avatar.
const fakeEventTypes = {
  'fake-1': 'Workshop',
  'fake-2': 'Developer Meeting',
  'fake-3': 'Tech Talk',
  'fake-4': 'Bonding',
  'fake-5': 'Leadership Meeting',
  'fake-6': 'Study Jam',
};
const fakeParticipantInitials = 'AMKHLT';
