import 'package:flutter/material.dart';
import 'package:gdgocms/core/theme/app_colors.dart';
import 'package:gdgocms/core/theme/app_fonts.dart';
import 'package:gdgocms/features/main/ui/profile/data/fake_profile.dart';

/// Form chỉnh sửa thông tin hồ sơ trực tiếp trên màn hình Profile.
class ProfileEditForm extends StatelessWidget {
  const ProfileEditForm({
    super.key,
    required this.formKey,
    required this.displayNameController,
    required this.usernameController,
    required this.selectedTeam,
    required this.teams,
    required this.onTeamChanged,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController displayNameController;
  final TextEditingController usernameController;
  final String? selectedTeam;
  final List<String> teams;
  final ValueChanged<String?> onTeamChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final String? dropdownValue =
        selectedTeam != null && teams.contains(selectedTeam)
        ? selectedTeam
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildFieldLabel('Display name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: displayNameController,
              textInputAction: TextInputAction.next,
              validator: validateDisplayName,
              style: AppTextStyles.subtitle1.copyWith(color: Colors.black87),
              decoration: _buildInputDecoration(hintText: 'Your name'),
            ),
            const SizedBox(height: 18),
            _buildFieldLabel('Username'),
            const SizedBox(height: 8),
            TextFormField(
              controller: usernameController,
              textInputAction: TextInputAction.done,
              validator: validateUsername,
              style: AppTextStyles.subtitle1.copyWith(color: Colors.black87),
              decoration: _buildInputDecoration(hintText: 'Your username'),
            ),
            const SizedBox(height: 18),
            _buildFieldLabel('Team'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: dropdownValue,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.grey,
              ),
              dropdownColor: AppColors.white,
              style: AppTextStyles.subtitle1.copyWith(color: Colors.black87),
              hint: Text(
                'Your team',
                style: AppTextStyles.subtitle1.copyWith(
                  color: AppColors.grey.withValues(alpha: 0.65),
                ),
              ),
              items: teams
                  .map(
                    (String team) => DropdownMenuItem<String>(
                      value: team,
                      child: Text(team),
                    ),
                  )
                  .toList(),
              onChanged: onTeamChanged,
              validator: (String? value) =>
                  validateTeam(value, allowedTeams: teams),
              decoration: _buildInputDecoration(hintText: 'Your team'),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Save',
                    style: AppTextStyles.title1.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.title2.copyWith(
        color: Colors.black,
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String hintText}) {
    const OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(color: AppColors.lightGrey),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTextStyles.subtitle1.copyWith(
        color: AppColors.grey.withValues(alpha: 0.65),
      ),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.red),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.red, width: 1.5),
      ),
    );
  }
}
