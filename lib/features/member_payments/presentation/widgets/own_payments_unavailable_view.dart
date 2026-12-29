import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/status_message_view.dart';

class OwnPaymentsUnavailableView extends StatelessWidget {
  final bool isOffline;
  final VoidCallback onRetry;

  const OwnPaymentsUnavailableView({
    super.key,
    required this.isOffline,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return StatusMessageView(
      icon: isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
      title: isOffline
          ? AppStrings.ownPaymentsOfflineTitle
          : AppStrings.ownPaymentsServerErrorTitle,
      message: isOffline
          ? AppStrings.ownPaymentsOfflineMessage
          : AppStrings.ownPaymentsServerErrorMessage,
      actionLabel: AppStrings.retryAction,
      onAction: onRetry,
    );
  }
}
