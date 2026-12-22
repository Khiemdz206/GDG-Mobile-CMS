import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/features/memories/data/memory.dart';
import 'package:gdgocms/features/memories/ui/memories_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final olderMemory = Memory(
    id: 'm1',
    imagePath: 'assets/images/teamwork.png',
    caption: 'Ảnh cũ',
    authorName: 'Team Mobile',
    createdAt: DateTime(2026, 11, 8, 20),
  );
  final newestMemory = Memory(
    id: 'm2',
    imagePath: 'assets/images/gdg.jpg',
    caption: 'Ảnh mới nhất',
    authorName: 'Ban truyền thông',
    createdAt: DateTime(2026, 11, 30, 19),
  );
  final middleMemory = Memory(
    id: 'm3',
    imagePath: 'assets/images/gdgsc.jpg',
    caption: 'Ảnh ở giữa',
    authorName: 'Team Design',
    createdAt: DateTime(2026, 11, 22, 10),
  );

  group('sortMemoriesNewestFirst', () {
    test('sắp xếp ảnh có createdAt mới nhất lên đầu', () {
      final result = sortMemoriesNewestFirst([
        olderMemory,
        newestMemory,
        middleMemory,
      ]);

      expect(result.map((m) => m.id).toList(), ['m2', 'm3', 'm1']);
    });

    test('không làm thay đổi danh sách gốc', () {
      final original = [olderMemory, newestMemory, middleMemory];

      final result = sortMemoriesNewestFirst(original);

      expect(original.map((m) => m.id).toList(), ['m1', 'm2', 'm3']);
      expect(identical(result, original), isFalse);
    });

    test('trả về danh sách rỗng khi đầu vào rỗng', () {
      expect(sortMemoriesNewestFirst(const []), isEmpty);
    });
  });

  group('MemoriesScreen', () {
    testWidgets('hiển thị tiêu đề, nút + và ảnh theo thứ tự mới nhất trước', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MemoriesScreen(
              memories: [olderMemory, newestMemory, middleMemory],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('GDGoC Memories'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images, hasLength(3));
      final assetNames = images
          .map((img) => (img.image as AssetImage).assetName)
          .toList();
      expect(assetNames, [
        'assets/images/gdg.jpg',
        'assets/images/gdgsc.jpg',
        'assets/images/teamwork.png',
      ]);
    });

    testWidgets('hiển thị thông báo rõ khi chưa có ảnh nào', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: MemoriesScreen(memories: [])),
        ),
      );
      await tester.pump();

      expect(find.text('GDGoC Memories'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Chưa có kỷ niệm nào'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('hiển thị icon lỗi khi đường dẫn ảnh không tồn tại', (
      tester,
    ) async {
      final brokenMemory = Memory(
        id: 'broken',
        imagePath: 'assets/images/does_not_exist.png',
        caption: 'Ảnh lỗi',
        authorName: 'Test',
        createdAt: DateTime(2026, 12, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MemoriesScreen(memories: [brokenMemory])),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });
  });
}
