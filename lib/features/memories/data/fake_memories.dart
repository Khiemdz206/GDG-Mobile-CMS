import 'package:gdgocms/features/memories/data/memory.dart';

/// Ảnh giả cho giai đoạn 1, dùng chung cho #10, #11 và #18.
/// Ảnh mẫu để thẳng trong assets/images/ (thư mục con sẽ không được đọc).
final List<Memory> fakeMemories = [
  Memory(
    id: 'fake-1',
    imagePath: 'assets/images/gdg.jpg',
    caption: 'Buổi ra mắt CLB',
    authorName: 'Ban truyền thông',
    createdAt: DateTime(2026, 11, 30, 19),
    reactionCount: 12,
    commentCount: 3,
  ),
  Memory(
    id: 'fake-2',
    imagePath: 'assets/images/gdgsc.jpg',
    caption: 'Flutter Workshop',
    authorName: 'Team Mobile',
    createdAt: DateTime(2026, 11, 22, 10),
    reactionCount: 8,
    commentCount: 1,
  ),
  Memory(
    id: 'fake-3',
    imagePath: 'assets/images/gdgsc_new.png',
    caption: 'Logo mới',
    authorName: 'Team Design',
    createdAt: DateTime(2026, 11, 15, 15),
    reactionCount: 20,
  ),
  Memory(
    id: 'fake-4',
    imagePath: 'assets/images/teamwork.png',
    caption: 'Họp team',
    authorName: 'Team Mobile',
    createdAt: DateTime(2026, 11, 8, 20),
  ),
];
