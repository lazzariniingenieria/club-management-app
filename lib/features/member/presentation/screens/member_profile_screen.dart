import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/logout_button.dart';
import '../../../admins/domain/usecases/change_own_password_use_case.dart';
import '../../../auth/presentation/widgets/change_own_password_link.dart';

class MemberProfileScreen extends StatelessWidget {
  const MemberProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.memberProfileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Semantics(
            header: true,
            child: Text(
              AppStrings.profileAccountSection.toUpperCase(),
              style: AppTextStyles.sectionLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const _AccountCard(),
          const SizedBox(height: AppSpacing.xl),
          const LogoutButton(),
          const ChangeOwnPasswordLink(onSave: _changePassword),
        ],
      ),
    );
  }

  static Future<Failure?> _changePassword(String newPassword) async {
    final result = await sl<ChangeOwnPasswordUseCase>()(newPassword);

    return result.getLeft().toNullable();
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.memberProfileSignsIn,
              style: AppTextStyles.labelLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.memberProfilePasswordHelp,
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
