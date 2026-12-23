import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';

/// Các ban/team trong CLB và màu chấm tương ứng trên thẻ thành viên.
enum MemberTeam {
  marcom('Marcom', AppColors.blue),
  operation('Operation', AppColors.yellow),
  developer('Developer', AppColors.red);

  const MemberTeam(this.label, this.color);

  final String label;
  final Color color;
}

/// Thông tin thành viên hiển thị ở màn Explore (giai đoạn 1 dùng dữ liệu giả).
class Member {
  const Member({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.team,
  });

  final String id;
  final String name;
  final String username;
  final String email;
  final MemberTeam team;

  /// Chữ cái đại diện trong avatar (lấy chữ cái đầu của tên gọi, giống Figma).
  String get initial {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isNotEmpty) {
      return parts.last[0].toUpperCase();
    }
    final String cleanUsername = username.trim();
    if (cleanUsername.isNotEmpty) {
      return cleanUsername[0].toUpperCase();
    }
    return '?';
  }
}

/// Lọc danh sách thành viên theo tên, username hoặc email (không phân biệt hoa/thường).
List<Member> filterMembers(List<Member> members, String query) {
  final String normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return List<Member>.unmodifiable(members);
  }
  return members.where((member) {
    return member.name.toLowerCase().contains(normalized) ||
        member.username.toLowerCase().contains(normalized) ||
        member.email.toLowerCase().contains(normalized);
  }).toList();
}

/// Danh sách thành viên giả cho giai đoạn 1 (Issue #7).
const List<Member> fakeMembers = [
  Member(
    id: 'fake-member-1',
    name: 'Do Manh Cuong',
    username: 'domanhcuong',
    email: 'domanhcuongthptahhnd@gmail.com',
    team: MemberTeam.developer,
  ),
  Member(
    id: 'fake-member-2',
    name: 'Nguyen Minh Anh',
    username: 'minhanh.marcom',
    email: 'minhanh.gdghust@gmail.com',
    team: MemberTeam.marcom,
  ),
  Member(
    id: 'fake-member-3',
    name: 'Tran Quang Huy',
    username: 'quanghuy_op',
    email: 'quanghuy.operation@gmail.com',
    team: MemberTeam.operation,
  ),
  Member(
    id: 'fake-member-4',
    name: 'Hoang Duc Manh',
    username: 'ducmanh.dev',
    email: 'ducmanh.hust@gmail.com',
    team: MemberTeam.developer,
  ),
  Member(
    id: 'fake-member-5',
    name: 'Le Thu Ha',
    username: 'thuha_mc',
    email: 'thuha.marcom@gmail.com',
    team: MemberTeam.marcom,
  ),
  Member(
    id: 'fake-member-6',
    name: 'Pham Tuan Kiet',
    username: 'tuankiet.op',
    email: 'tuankiet.gdghust@gmail.com',
    team: MemberTeam.operation,
  ),
];
