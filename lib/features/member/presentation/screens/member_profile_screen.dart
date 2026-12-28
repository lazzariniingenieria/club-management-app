import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/formatters/display_formats.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../../../../shared/widgets/logout_button.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../auth/presentation/widgets/change_own_password_link.dart';
import '../../../member_profile/domain/entities/own_profile.dart';
import '../cubit/member_profile_cubit.dart';
import '../cubit/member_profile_state.dart';

class MemberProfileScreen extends StatelessWidget {
  const MemberProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MemberProfileCubit>(
      create: (_) => sl<MemberProfileCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.memberProfileTitle)),
        body: const _ProfileBody(),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<MemberProfileCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const _SectionTitle(AppStrings.profileAccountSection),
          const SizedBox(height: AppSpacing.md),
          const _AccountCard(),
          const _FamilyGroupSection(),
          const SizedBox(height: AppSpacing.xl),
          const LogoutButton(),
          ChangeOwnPasswordLink(
            onSave: (newPassword) =>
                context.read<MemberProfileCubit>().changePassword(newPassword),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;

  const _SectionTitle(this.label);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(label.toUpperCase(), style: AppTextStyles.sectionLabel),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final List<Widget> children;

  const _ProfileCard({required this.children});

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
          children: children,
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MemberProfileCubit, MemberProfileState>(
      builder: (context, state) => _ProfileCard(
        children: [
          ...switch (state) {
            MemberProfileLoading() => const [
                SkeletonBox(height: 20, width: 180),
                SizedBox(height: AppSpacing.md),
              ],
            MemberProfileReady(:final profile) => _identityOf(profile),
            MemberProfileFailure() => const <Widget>[],
          },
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
    );
  }

  static List<Widget> _identityOf(OwnProfile profile) {
    final dni = profile.dni;

    return [
      Text(profile.fullName, style: AppTextStyles.titleMedium),
      Text(
        dni == null
            ? AppStrings.memberWithoutDni
            : AppStrings.memberProfileDni(DisplayFormats.dni(dni)),
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.md),
    ];
  }
}

class _FamilyGroupSection extends StatelessWidget {
  const _FamilyGroupSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MemberProfileCubit, MemberProfileState>(
      builder: (context, state) => switch (state) {
        MemberProfileLoading() => const SizedBox.shrink(),
        MemberProfileFailure(:final isOffline) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: InlineErrorCard(
              title: AppStrings.memberProfileErrorTitle,
              message: isOffline
                  ? AppStrings.networkErrorMessage
                  : AppStrings.ledgerServerErrorMessage,
              onRetry: () => context.read<MemberProfileCubit>().load(),
            ),
          ),
        MemberProfileReady(:final profile) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle(
                  AppStrings.memberProfileFamilyGroupSection,
                ),
                const SizedBox(height: AppSpacing.md),
                _ProfileCard(children: _familyGroupOf(profile)),
              ],
            ),
          ),
      },
    );
  }

  static List<Widget> _familyGroupOf(OwnProfile profile) {
    if (!profile.hasFamilyGroup) {
      return [
        Text(
          AppStrings.memberProfileNoFamilyGroup,
          style: AppTextStyles.bodyMedium,
        ),
      ];
    }

    return [
      Text(
        profile.familyGroupName ?? AppStrings.memberProfileUnnamedFamilyGroup,
        style: AppTextStyles.labelLarge,
      ),
      const SizedBox(height: AppSpacing.xs),
      if (profile.familyMembers.isEmpty)
        Text(
          AppStrings.memberProfileAloneInFamilyGroup,
          style: AppTextStyles.bodyMedium,
        ),
      for (final relative in profile.familyMembers)
        Text(relative.fullName, style: AppTextStyles.bodyMedium),
    ];
  }
}
