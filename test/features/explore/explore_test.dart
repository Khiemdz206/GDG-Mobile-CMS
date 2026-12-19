import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/features/explore/data/fake_members.dart';
import 'package:gdgocms/features/explore/ui/explore_screen.dart';

void main() {
  group('filterMembers', () {
    test(
      'trả về toàn bộ danh sách khi từ khóa rỗng hoặc chỉ có khoảng trắng',
      () {
        expect(filterMembers(fakeMembers, ''), hasLength(fakeMembers.length));
        expect(
          filterMembers(fakeMembers, '   '),
          hasLength(fakeMembers.length),
        );
      },
    );

    test('tìm được theo tên không phân biệt hoa thường', () {
      final results = filterMembers(fakeMembers, 'manh cuong');
      expect(results.map((m) => m.id), ['fake-member-1']);
    });

    test('tìm được theo username', () {
      final results = filterMembers(fakeMembers, 'minhanh.marcom');
      expect(results.map((m) => m.id), ['fake-member-2']);
    });

    test('tìm được theo email', () {
      final results = filterMembers(
        fakeMembers,
        'quanghuy.operation@gmail.com',
      );
      expect(results.map((m) => m.id), ['fake-member-3']);
    });

    test('trả về danh sách rỗng khi không có thành viên khớp', () {
      expect(filterMembers(fakeMembers, 'khong-ton-tai'), isEmpty);
    });
  });

  group('Member & MemberTeam', () {
    test('ánh xạ đúng 3 màu cho Marcom, Operation, Developer', () {
      expect(MemberTeam.marcom.color, AppColors.blue);
      expect(MemberTeam.operation.color, AppColors.yellow);
      expect(MemberTeam.developer.color, AppColors.red);
    });

    test('lấy đúng chữ cái đầu cho avatar kể cả khi thiếu tên', () {
      const normal = Member(
        id: '1',
        name: 'Do Manh Cuong',
        username: 'cuong',
        email: 'c@example.com',
        team: MemberTeam.developer,
      );
      const emptyName = Member(
        id: '2',
        name: '   ',
        username: 'alice',
        email: 'a@example.com',
        team: MemberTeam.marcom,
      );

      expect(normal.initial, 'C');
      expect(emptyName.initial, 'A');
    });
  });

  group('ExploreScreen widget', () {
    testWidgets('hiển thị danh sách và lọc theo từ khóa tìm kiếm', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ExploreScreen()));

      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Do Manh Cuong'), findsOneWidget);
      expect(find.text('Nguyen Minh Anh'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'quanghuy_op');
      await tester.pump();

      expect(find.text('Tran Quang Huy'), findsOneWidget);
      expect(find.text('Do Manh Cuong'), findsNothing);

      await tester.enterText(find.byType(TextField), 'no-match-xyz');
      await tester.pump();

      expect(find.text('No members found'), findsOneWidget);
    });

    testWidgets('hiển thị thông báo rõ khi danh sách thành viên rỗng', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: ExploreScreen(members: [])),
      );

      expect(find.text('No members yet'), findsOneWidget);
    });
  });
}
