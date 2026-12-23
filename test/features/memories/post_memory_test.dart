import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/features/memories/data/memory.dart';
import 'package:gdgocms/features/memories/data/post_memory_helper.dart';
import 'package:gdgocms/features/memories/ui/post_memory_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Kiểm tra logic chọn và đăng ảnh Memories', () {
    test(
      'extractImageExtension đọc đúng đuôi file không phân biệt hoa thường',
      () {
        expect(extractImageExtension('assets/images/GDG.JPG'), 'jpg');
        expect(extractImageExtension('photo.heic'), 'heic');
        expect(extractImageExtension('no_extension'), '');
        expect(extractImageExtension('trailing_dot.'), '');
      },
    );

    test(
      'validateMemoryImage chấp nhận jpg, jpeg, png, webp, heic <= 5 MB',
      () {
        for (final String ext in <String>[
          'jpg',
          'jpeg',
          'png',
          'webp',
          'heic',
        ]) {
          expect(
            validateMemoryImage(
              fileNameOrPath: 'sample.$ext',
              sizeBytes: kMaxMemoryImageBytes,
            ),
            isNull,
          );
        }
      },
    );

    test('validateMemoryImage chặn rỗng, sai định dạng và quá 5 MB', () {
      expect(
        validateMemoryImage(fileNameOrPath: '', sizeBytes: 1024),
        isNotNull,
      );
      expect(
        validateMemoryImage(fileNameOrPath: 'doc.pdf', sizeBytes: 1024),
        contains('Định dạng ảnh không hợp lệ'),
      );
      expect(
        validateMemoryImage(fileNameOrPath: 'anim.gif', sizeBytes: 1024),
        contains('Định dạng ảnh không hợp lệ'),
      );
      expect(
        validateMemoryImage(
          fileNameOrPath: 'heavy.jpg',
          sizeBytes: kMaxMemoryImageBytes + 1,
        ),
        contains('5 MB'),
      );
      expect(
        validateMemoryImage(fileNameOrPath: 'empty.png', sizeBytes: 0),
        isNotNull,
      );
    });

    test('validateMemoryCaption cho phép rỗng và chặn quá 500 ký tự', () {
      expect(validateMemoryCaption(''), isNull);
      expect(validateMemoryCaption('a' * kMaxMemoryCaptionLength), isNull);
      expect(
        validateMemoryCaption('a' * (kMaxMemoryCaptionLength + 1)),
        isNotNull,
      );
    });

    test('buildMemoryStoragePath tạo đường dẫn <userId>/<fileName> hợp lệ', () {
      expect(
        buildMemoryStoragePath(userId: 'user-123', fileName: 'pic.jpg'),
        'user-123/pic.jpg',
      );
      expect(
        () => buildMemoryStoragePath(userId: '', fileName: 'pic.jpg'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => buildMemoryStoragePath(userId: 'a/b', fileName: 'pic.jpg'),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'createMemoryDraft và prependFakeMemory đưa ảnh mới lên đầu danh sách',
      () {
        final List<Memory> memories = <Memory>[
          Memory(
            id: 'old-1',
            imagePath: 'assets/images/gdg.jpg',
            caption: 'Ảnh cũ',
            authorName: 'Minh',
            createdAt: DateTime(2026, 12, 1),
          ),
        ];

        final Memory created = createMemoryDraft(
          imagePath: 'assets/images/gdgsc.jpg',
          sizeBytes: 200 * 1024,
          caption: '  Anh này đẹp zai quá  ',
          now: DateTime(2026, 12, 16, 20),
        );
        prependFakeMemory(created, target: memories);

        expect(memories, hasLength(2));
        expect(memories.first.imagePath, 'assets/images/gdgsc.jpg');
        expect(memories.first.caption, 'Anh này đẹp zai quá');
        expect(memories.last.id, 'old-1');
      },
    );

    test('createMemoryDraft ném FormatException khi chưa chọn ảnh', () {
      expect(
        () => createMemoryDraft(
          imagePath: null,
          sizeBytes: null,
          caption: 'Chưa chọn ảnh',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('PostMemoryScreen (Giai đoạn 1)', () {
    testWidgets('báo lỗi khi bấm Đăng mà chưa chọn ảnh', (
      WidgetTester tester,
    ) async {
      final List<Memory> localMemories = <Memory>[];

      await tester.pumpWidget(
        MaterialApp(home: PostMemoryScreen(targetMemories: localMemories)),
      );

      await tester.ensureVisible(find.text('Đăng'));
      await tester.tap(find.text('Đăng'));
      await tester.pumpAndSettle();

      expect(
        find.text('Vui lòng chọn hoặc chụp một ảnh trước khi đăng.'),
        findsOneWidget,
      );
      expect(localMemories, isEmpty);
    });

    testWidgets(
      'chụp ảnh mẫu, nhập chú thích và bấm Đăng sẽ thêm vào đầu danh sách',
      (WidgetTester tester) async {
        final List<Memory> localMemories = <Memory>[
          Memory(
            id: 'existing-1',
            imagePath: 'assets/images/teamwork.png',
            caption: 'Ảnh cũ',
            authorName: 'Team',
            createdAt: DateTime(2026, 12, 1),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(home: PostMemoryScreen(targetMemories: localMemories)),
        );

        await tester.ensureVisible(find.byIcon(Icons.camera_alt_outlined));
        await tester.tap(find.byIcon(Icons.camera_alt_outlined));
        await tester.pumpAndSettle();

        // Đóng SnackBar chụp mẫu để không che nút Đăng ở cuối khung test.
        ScaffoldMessenger.of(
          tester.element(find.byType(PostMemoryScreen)),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Khoảnh khắc GDG');
        await tester.pump();

        expect(find.text('Khoảnh khắc GDG'), findsAtLeastNWidgets(1));

        await tester.ensureVisible(find.text('Đăng'));
        await tester.tap(find.text('Đăng'));
        await tester.pumpAndSettle();

        expect(localMemories, hasLength(2));
        expect(
          localMemories.first.imagePath,
          kSampleMemoryPhotos.first.assetPath,
        );
        expect(localMemories.first.caption, 'Khoảnh khắc GDG');
      },
    );
  });
}
