import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/coming_soon_view.dart';

class MemberReservationsScreen extends StatelessWidget {
  const MemberReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.memberReservationsTitle)),
      body: const ComingSoonView(
        icon: Icons.sports_tennis_rounded,
        title: AppStrings.memberReservationsTitle,
        message: AppStrings.memberReservationsComingSoon,
      ),
    );
  }
}
