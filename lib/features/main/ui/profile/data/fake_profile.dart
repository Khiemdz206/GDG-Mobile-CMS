/// Dữ liệu hồ sơ giả và logic kiểm tra form cho Giai đoạn 1 (issue #8).
///
/// Chưa nối Supabase: màn hình Profile đọc/cập nhật bản sao trên bộ nhớ máy.
/// Khi sang Giai đoạn 2, chỉ cần thay lớp dữ liệu này bằng [ProfileService].
const List<String> kProfileTeams = <String>[
  'Dev',
  'Design',
  'Media',
  'Event',
  'HR',
  'PR',
];

/// Bản nháp hồ sơ hiển thị và chỉnh sửa trên màn hình Profile.
class ProfileDraft {
  const ProfileDraft({
    required this.memberCode,
    required this.displayName,
    required this.username,
    required this.role,
    required this.team,
    this.avatarAsset,
    this.coverAsset,
  });

  final String memberCode;
  final String displayName;
  final String username;
  final String role;
  final String team;
  final String? avatarAsset;
  final String? coverAsset;

  /// Tên hiển thị ưu tiên họ tên, sau đó đến username, cuối cùng là mặc định.
  String get resolvedDisplayName {
    final String name = displayName.trim();
    if (name.isNotEmpty) {
      return name;
    }
    final String cleanUsername = normalizeUsername(username);
    if (cleanUsername.isNotEmpty) {
      return cleanUsername;
    }
    return 'GDG Member';
  }

  /// Username hiển thị cạnh mã số theo mẫu thiết kế (`#username`).
  String get formattedUsername {
    final String clean = normalizeUsername(username);
    return clean.isEmpty ? '#username' : '#$clean';
  }

  /// Dòng vai trò bên dưới mã số, ví dụ: `Dev team member`.
  String get roleLine {
    final String cleanTeam = team.trim();
    final String cleanRole = role.trim().isEmpty ? 'member' : role.trim();
    if (cleanTeam.isEmpty) {
      return cleanRole;
    }
    return '$cleanTeam team ${cleanRole.toLowerCase()}';
  }

  /// Chữ cái đại diện trong avatar khi chưa có ảnh.
  String get avatarInitial {
    final String source = resolvedDisplayName.trim();
    if (source.isEmpty) {
      return 'G';
    }
    return source.substring(0, 1).toUpperCase();
  }

  /// Mã số thành viên hiển thị trên đầu trang.
  String get resolvedMemberCode {
    final String code = memberCode.trim();
    return code.isEmpty ? 'Chưa có mã số' : code;
  }

  ProfileDraft copyWith({
    String? memberCode,
    String? displayName,
    String? username,
    String? role,
    String? team,
    String? avatarAsset,
    String? coverAsset,
  }) {
    return ProfileDraft(
      memberCode: memberCode ?? this.memberCode,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      role: role ?? this.role,
      team: team ?? this.team,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      coverAsset: coverAsset ?? this.coverAsset,
    );
  }
}

/// Hồ sơ giả mặc định cho Giai đoạn 1.
const ProfileDraft initialFakeProfile = ProfileDraft(
  memberCode: '202412345',
  displayName: 'Chi Minh',
  username: 'username',
  role: 'member',
  team: 'Dev',
);

/// Bỏ khoảng trắng và ký tự `#` hoặc `@` ở đầu username (nếu người dùng nhập kèm).
String normalizeUsername(String raw) {
  String value = raw.trim();
  while (value.startsWith('#') || value.startsWith('@')) {
    value = value.substring(1).trim();
  }
  return value;
}

/// Kiểm tra trường Display name.
String? validateDisplayName(String? value) {
  final String trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) {
    return 'Vui lòng nhập tên hiển thị.';
  }
  if (trimmed.length > 50) {
    return 'Tên hiển thị tối đa 50 ký tự.';
  }
  return null;
}

final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._-]+$');

/// Kiểm tra trường Username.
String? validateUsername(String? value) {
  final String clean = normalizeUsername(value ?? '');
  if (clean.isEmpty) {
    return 'Vui lòng nhập username.';
  }
  if (clean.length < 3) {
    return 'Username cần ít nhất 3 ký tự.';
  }
  if (clean.length > 30) {
    return 'Username tối đa 30 ký tự.';
  }
  if (!_usernamePattern.hasMatch(clean)) {
    return 'Username chỉ gồm chữ không dấu, số và ký tự ., _, -.';
  }
  return null;
}

/// Kiểm tra lựa chọn Team.
String? validateTeam(
  String? value, {
  List<String> allowedTeams = kProfileTeams,
}) {
  final String trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) {
    return 'Vui lòng chọn team.';
  }
  if (!allowedTeams.contains(trimmed)) {
    return 'Team không nằm trong danh sách hợp lệ.';
  }
  return null;
}

/// Kiểm tra toàn bộ form và trả về [ProfileDraft] đã cập nhật.
///
/// Ném [FormatException] với thông báo tiếng Việt nếu có trường không hợp lệ.
ProfileDraft applyProfileForm(
  ProfileDraft current, {
  required String displayName,
  required String username,
  required String? team,
  List<String> allowedTeams = kProfileTeams,
}) {
  final String? nameError = validateDisplayName(displayName);
  if (nameError != null) {
    throw FormatException(nameError);
  }
  final String? usernameError = validateUsername(username);
  if (usernameError != null) {
    throw FormatException(usernameError);
  }
  final String? teamError = validateTeam(team, allowedTeams: allowedTeams);
  if (teamError != null) {
    throw FormatException(teamError);
  }

  return current.copyWith(
    displayName: displayName.trim(),
    username: normalizeUsername(username),
    team: team!.trim(),
  );
}
