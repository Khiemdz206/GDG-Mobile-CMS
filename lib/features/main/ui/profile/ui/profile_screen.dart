import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gdgocms/core/error/error_messages.dart';
import 'package:gdgocms/core/network/auth_service.dart';
import 'package:gdgocms/core/router/app_router.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/main/ui/profile/data/fake_profile.dart';
import 'package:gdgocms/features/main/ui/profile/ui/widgets/profile_edit_form.dart';
import 'package:gdgocms/features/main/ui/profile/ui/widgets/profile_header.dart';

/// Màn hình Hồ sơ (Profile) — Giai đoạn 1 dùng dữ liệu giả trên máy,
/// chưa nối Supabase hay tải ảnh lên Storage.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.initialProfile = initialFakeProfile});

  final ProfileDraft initialProfile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  late ProfileDraft _profile;
  late TextEditingController _displayNameController;
  late TextEditingController _usernameController;
  String? _selectedTeam;

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _displayNameController = TextEditingController(text: _profile.displayName);
    _usernameController = TextEditingController(text: _profile.username);
    _selectedTeam = kProfileTeams.contains(_profile.team)
        ? _profile.team
        : null;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _showStageOneNotice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      final ProfileDraft updated = applyProfileForm(
        _profile,
        displayName: _displayNameController.text,
        username: _usernameController.text,
        team: _selectedTeam,
      );
      setState(() {
        _profile = updated;
        _displayNameController.text = updated.displayName;
        _usernameController.text = updated.username;
        _selectedTeam = updated.team;
      });
      _showStageOneNotice(
        'Đã cập nhật dữ liệu mẫu trên máy (chưa lưu lên Supabase ở Giai đoạn 1).',
      );
    } on FormatException catch (error) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: AppColors.red,
          ),
        );
    }
  }

  Future<void> _handleLogout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn rời khỏi hệ thống GDG CMS?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy', style: TextStyle(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Đăng xuất',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) {
      return;
    }

    try {
      await _authService.logout();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMessage(error)),
            backgroundColor: AppColors.red,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProfileHeader(
              profile: _profile,
              onBack: _handleBack,
              onNotificationTap: () => _showStageOneNotice(
                'Tính năng thông báo chưa được kết nối ở Giai đoạn 1.',
              ),
              onEditCover: () => _showStageOneNotice(
                'Tính năng đổi ảnh bìa sẽ kết nối Supabase Storage ở Giai đoạn 2.',
              ),
              onEditAvatar: () => _showStageOneNotice(
                'Tính năng đổi ảnh đại diện sẽ kết nối Supabase Storage ở Giai đoạn 2.',
              ),
            ),
            ProfileEditForm(
              formKey: _formKey,
              displayNameController: _displayNameController,
              usernameController: _usernameController,
              selectedTeam: _selectedTeam,
              teams: kProfileTeams,
              onTeamChanged: (String? value) {
                setState(() => _selectedTeam = value);
              },
              onSave: _handleSave,
            ),
            Center(
              child: TextButton.icon(
                onPressed: _handleLogout,
                icon: const Icon(Icons.logout, size: 18, color: AppColors.red),
                label: Text(
                  'Đăng xuất',
                  style: AppTextStyles.title2.copyWith(color: AppColors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
