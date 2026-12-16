import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/main/ui/profile/data/fake_profile.dart';

/// Phần đầu màn hình Profile: ảnh bìa, thanh tiêu đề, avatar có nút máy ảnh,
/// mã số thành viên, username và vai trò theo nhóm.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.onBack,
    required this.onNotificationTap,
    required this.onEditCover,
    required this.onEditAvatar,
  });

  final ProfileDraft profile;
  final VoidCallback onBack;
  final VoidCallback onNotificationTap;
  final VoidCallback onEditCover;
  final VoidCallback onEditAvatar;

  static const double _coverBaseHeight = 168;
  static const double _avatarRadius = 44;
  static const double _avatarBorderWidth = 4;
  static const double _avatarOverlapBelowCover = 30;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;
    final double coverHeight = topInset + _coverBaseHeight;
    const double avatarTotalDiameter = (_avatarRadius + _avatarBorderWidth) * 2;
    final double avatarTop =
        coverHeight - avatarTotalDiameter + _avatarOverlapBelowCover;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: coverHeight + _avatarOverlapBelowCover + 8,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: coverHeight,
                child: GestureDetector(
                  onTap: onEditCover,
                  child: _buildCoverBackground(),
                ),
              ),
              Positioned(
                top: topInset + 4,
                left: 8,
                right: 8,
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: onBack,
                      tooltip: 'Quay lại',
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Profile',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title1.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onNotificationTap,
                      tooltip: 'Thông báo',
                      icon: const Icon(
                        Icons.notifications,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(left: 18, top: avatarTop, child: _buildAvatar()),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 10,
                runSpacing: 4,
                children: <Widget>[
                  Text(
                    profile.resolvedMemberCode,
                    style: AppTextStyles.h3.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      profile.formattedUsername,
                      style: AppTextStyles.title2.copyWith(
                        color: AppColors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                profile.roleLine,
                style: AppTextStyles.subtitle1.copyWith(
                  color: Colors.black87,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCoverBackground() {
    final String? coverAsset = profile.coverAsset;
    final Widget background = coverAsset != null && coverAsset.isNotEmpty
        ? Image.asset(
            coverAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildGradientCover(),
          )
        : _buildGradientCover();

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        background,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: 0.45),
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradientCover() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.blue.withValues(alpha: 0.85),
            AppColors.blue.withValues(alpha: 0.55),
            AppColors.red.withValues(alpha: 0.55),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final String? avatarAsset = profile.avatarAsset;
    final bool hasAsset = avatarAsset != null && avatarAsset.isNotEmpty;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.white,
              width: _avatarBorderWidth,
            ),
          ),
          child: CircleAvatar(
            radius: _avatarRadius,
            backgroundColor: AppColors.red,
            backgroundImage: hasAsset ? AssetImage(avatarAsset) : null,
            child: hasAsset
                ? null
                : Text(
                    profile.avatarInitial,
                    style: AppTextStyles.h1.copyWith(
                      color: AppColors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                  ),
          ),
        ),
        Positioned(
          right: 2,
          bottom: 0,
          child: Material(
            color: AppColors.lightGrey,
            shape: const CircleBorder(),
            elevation: 1,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEditAvatar,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 16,
                  color: AppColors.grey,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
