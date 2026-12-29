import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/confirmation_dialog.dart';
import '../../../courts/presentation/formatting/court_block_formats.dart';
import '../../../reservations/presentation/formatting/reservation_formats.dart';
import '../../domain/entities/own_reservation.dart';
import '../cubit/own_reservations_cubit.dart';
import 'own_reservation_tile.dart';

class CancellableReservationTile extends StatefulWidget {
  final OwnReservation reservation;
  final DateTime now;

  const CancellableReservationTile({
    super.key,
    required this.reservation,
    required this.now,
  });

  @override
  State<CancellableReservationTile> createState() =>
      _CancellableReservationTileState();
}

class _CancellableReservationTileState
    extends State<CancellableReservationTile> {
  bool _isBusy = false;

  bool get _isRequest =>
      widget.reservation.status == OwnReservationStatus.pending;

  ConfirmationDialog _confirmation() {
    final reservation = widget.reservation;
    final when = AppStrings.reservationDayAndHours(
      CourtBlockFormats.day(reservation.date),
      ReservationFormats.hours(reservation.startTime, reservation.endTime),
    );

    return ConfirmationDialog(
      title: _isRequest
          ? AppStrings.ownRequestCancelTitle
          : AppStrings.ownReservationCancelTitle,
      message: AppStrings.ownReservationCancelMessage(
        reservation.courtName,
        when,
      ),
      confirmLabel: _isRequest
          ? AppStrings.ownRequestCancelConfirm
          : AppStrings.reservationCancelConfirm,
      dismissLabel: AppStrings.backAction,
      isDestructive: true,
    );
  }

  Future<void> _cancel() async {
    final cubit = context.read<OwnReservationsCubit>();
    final done = _isRequest
        ? AppStrings.ownRequestCancelled
        : AppStrings.reservationCancelled;
    final confirmed = await ConfirmationDialog.show(context, _confirmation());
    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);
    final failure = await cubit.cancel(widget.reservation.id);
    if (!mounted) return;

    setState(() => _isBusy = false);
    showAppSnackBar(
      context,
      failure == null ? done : _messageOf(failure),
      isError: failure != null,
    );
  }

  static String _messageOf(Failure failure) => switch (failure) {
        ConflictFailure() => AppStrings.ownReservationAlreadyResolved,
        ValidationFailure() => AppStrings.ownReservationNotCancellable,
        _ => failure.userMessage,
      };

  @override
  Widget build(BuildContext context) {
    final canBeCancelled = widget.reservation.canBeCancelledAt(widget.now);

    return OwnReservationTile(
      reservation: widget.reservation,
      now: widget.now,
      action: canBeCancelled
          ? _CancelButton(
              reservation: widget.reservation,
              onPressed: _isBusy ? null : _cancel,
            )
          : null,
    );
  }
}

class _CancelButton extends StatelessWidget {
  final OwnReservation reservation;
  final VoidCallback? onPressed;

  const _CancelButton({required this.reservation, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      label: AppStrings.reservationCancelSemantics(
        ReservationFormats.hours(reservation.startTime, reservation.endTime),
        reservation.courtName,
      ),
      onTap: onPressed,
      child: TextButton(
        onPressed: onPressed,
        child: const Text(AppStrings.reservationCancel),
      ),
    );
  }
}
