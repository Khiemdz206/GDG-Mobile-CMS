import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/features/main/ui/profile/data/fake_profile.dart';
import 'package:gdgocms/features/main/ui/profile/ui/profile_screen.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('ProfileDraft', () {
    test('định dạng đúng username, vai trò và chữ cái avatar mặc định', () {
      expect(initialFakeProfile.resolvedMemberCode, '202412345');
      expect(initialFakeProfile.formattedUsername, '#username');
      expect(initialFakeProfile.roleLine, 'Dev team member');
      expect(initialFakeProfile.avatarInitial, 'C');
    });

    test('dữ liệu rỗng vẫn có giá trị hiển thị dự phòng hợp lệ', () {
      const ProfileDraft empty = ProfileDraft(
        memberCode: '   ',
        displayName: '',
        username: '  ',
        role: '',
        team: '',
      );

      expect(empty.resolvedMemberCode, 'Chưa có mã số');
      expect(empty.resolvedDisplayName, 'GDG Member');
      expect(empty.formattedUsername, '#username');
      expect(empty.roleLine, 'member');
      expect(empty.avatarInitial, 'G');
    });
  });

  group('Kiểm tra và cập nhật form hồ sơ', () {
    test('normalizeUsername loại bỏ khoảng trắng và tiền tố # hoặc @', () {
      expect(normalizeUsername('  @#trantrikien  '), 'trantrikien');
      expect(normalizeUsername('#dev_01'), 'dev_01');
    });

    test('validateDisplayName chặn rỗng và quá 50 ký tự', () {
      expect(validateDisplayName(''), isNotNull);
      expect(validateDisplayName('   '), isNotNull);
      expect(validateDisplayName('a' * 51), isNotNull);
      expect(validateDisplayName('Trần Trí Kiên'), isNull);
    });

    test('validateUsername kiểm tra độ dài và ký tự cho phép', () {
      expect(validateUsername(''), isNotNull);
      expect(validateUsername('ab'), isNotNull);
      expect(validateUsername('a' * 31), isNotNull);
      expect(validateUsername('ten co dau'), isNotNull);
      expect(validateUsername('@kien.dev_01'), isNull);
    });

    test('validateTeam kiểm tra giá trị nằm trong danh sách team', () {
      expect(validateTeam(null), isNotNull);
      expect(validateTeam(''), isNotNull);
      expect(validateTeam('UnknownTeam'), isNotNull);
      expect(validateTeam('Dev'), isNull);
    });

    test('applyProfileForm trả về bản sao đã làm sạch khi hợp lệ', () {
      final ProfileDraft updated = applyProfileForm(
        initialFakeProfile,
        displayName: '  Trần Trí Kiên  ',
        username: '  #trantrikien  ',
        team: 'Design',
      );

      expect(updated.displayName, 'Trần Trí Kiên');
      expect(updated.username, 'trantrikien');
      expect(updated.formattedUsername, '#trantrikien');
      expect(updated.team, 'Design');
      expect(updated.roleLine, 'Design team member');
      expect(updated.avatarInitial, 'T');
    });

    test('applyProfileForm ném FormatException khi dữ liệu không hợp lệ', () {
      expect(
        () => applyProfileForm(
          initialFakeProfile,
          displayName: '',
          username: 'kien_dev',
          team: 'Dev',
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => applyProfileForm(
          initialFakeProfile,
          displayName: 'Kiên',
          username: 'k',
          team: 'Dev',
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => applyProfileForm(
          initialFakeProfile,
          displayName: 'Kiên',
          username: 'kien_dev',
          team: 'Invalid',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('ProfileScreen (Giai đoạn 1)', () {
    testWidgets('hiển thị đầy đủ header và form sửa trực tiếp theo thiết kế', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('202412345'), findsOneWidget);
      expect(find.text('#username'), findsOneWidget);
      expect(find.text('Dev team member'), findsOneWidget);
      expect(find.text('Display name'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Team'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('cập nhật header khi nhập hợp lệ và bấm Save', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      final Finder textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Trần Trí Kiên');
      await tester.enterText(textFields.at(1), '#trantrikien');

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('#trantrikien'), findsOneWidget);
      expect(find.text('T'), findsOneWidget);
    });

    testWidgets('báo lỗi khi để trống Display name và bấm Save', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      final Finder textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), '');

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Vui lòng nhập tên hiển thị.'), findsOneWidget);
    });
  });
}
