import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../admins/presentation/widgets/new_password_sheet.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

class ChangeOwnPasswordLink extends StatelessWidget {
  final PasswordSave onSave;

  const ChangeOwnPasswordLink({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: TextButton(
        onPressed: () => _changePassword(context),
        child: const Text(AppStrings.profileChangePassword),
      ),
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final changed = await NewPasswordSheet.show(
      context,
      NewPasswordSheet(
        title: AppStrings.passwordSheetTitle,
        notice: AppStrings.passwordChangeNotice,
        actionLabel: AppStrings.passwordChangeAction,
        onSave: onSave,
      ),
    );
    if (changed && context.mounted) await _signInAgain(context);
  }

  Future<void> _signInAgain(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.passwordChangedTitle),
        content: const Text(AppStrings.passwordChangedMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.passwordChangedAction),
          ),
        ],
      ),
    );
    authBloc.add(const AuthLogoutRequested());
  }
}
