import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_notice.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/summary_table.dart';
import '../../../courts/presentation/formatting/court_block_formats.dart';
import '../../../reservations/presentation/formatting/reservation_formats.dart';
import '../cubit/send_request_cubit.dart';
import '../cubit/send_request_state.dart';
import 'own_request_review_args.dart';

class OwnRequestReviewScreen extends StatelessWidget {
  final OwnRequestReviewArgs args;

  const OwnRequestReviewScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SendRequestCubit>(
      create: (_) => sl<SendRequestCubit>(),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.ownRequestReviewTitle)),
        body: _ReviewBody(args: args),
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  final OwnRequestReviewArgs args;

  const _ReviewBody({required this.args});

  void _onStateChanged(BuildContext context, SendRequestState state) {
    switch (state) {
      case SendRequestSent():
        showAppSnackBar(context, AppStrings.ownRequestSent);
        context.go(AppRoutes.memberReservations);
      case SendRequestFailure(:final message):
        showAppSnackBar(context, message, isError: true);
      case SendRequestIdle():
      case SendRequestInProgress():
      case SendRequestSlotLost():
        break;
    }
  }

  List<SummaryRow> get _rows => [
        SummaryRow(AppStrings.reservationFormCourt, args.courtName),
        SummaryRow(
          AppStrings.reservationFormDay,
          CourtBlockFormats.day(args.request.date),
        ),
        SummaryRow(
          AppStrings.reservationFormStart,
          ReservationFormats.hours(
            args.request.startTime,
            args.request.endTime,
          ),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SendRequestCubit, SendRequestState>(
      listener: _onStateChanged,
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SummaryTable(rows: _rows),
          const SizedBox(height: AppSpacing.lg),
          if (state case SendRequestSlotLost(:final message))
            AppNotice(tone: AppNoticeTone.danger, message: message)
          else
            const AppNotice(message: AppStrings.ownRequestNeedsApproval),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            text: AppStrings.ownRequestSend,
            isLoading: state is SendRequestInProgress,
            onPressed: state is SendRequestSlotLost
                ? null
                : () => context.read<SendRequestCubit>().send(args.request),
          ),
        ],
      ),
    );
  }
}
