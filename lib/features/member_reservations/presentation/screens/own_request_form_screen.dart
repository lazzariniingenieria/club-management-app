import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../courts/domain/entities/clock_time.dart';
import '../../../courts/presentation/widgets/court_date_field.dart';
import '../../../reservations/domain/entities/start_option.dart';
import '../../../reservations/presentation/widgets/reservation_slot_fields.dart';
import '../../domain/entities/court_availability.dart';
import '../../domain/entities/own_reservation_request.dart';
import '../cubit/request_day_cubit.dart';
import '../cubit/request_day_state.dart';
import 'own_request_review_args.dart';

class OwnRequestFormScreen extends StatelessWidget {
  const OwnRequestFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RequestDayCubit>(
      create: (_) => sl<RequestDayCubit>()..showDay(DateTime.now()),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.ownRequestFormTitle)),
        body: const _RequestForm(),
      ),
    );
  }
}

class _RequestForm extends StatefulWidget {
  const _RequestForm();

  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _day = _today;
  int? _courtId;
  int _durationMinutes = SlotRules.defaultDurationMinutes;
  ClockTime? _start;

  void _setDay(DateTime day) {
    setState(() {
      _day = day;
      _start = null;
    });
    context.read<RequestDayCubit>().showDay(day);
  }

  void _setCourt(int courtId) => setState(() {
        _courtId = courtId;
        _start = null;
      });

  void _setDuration(int minutes) => setState(() {
        _durationMinutes = minutes;
        _start = null;
      });

  void _dropUnavailableStart(BuildContext context, RequestDayState state) {
    if (state is! RequestDayReady || _start == null) return;

    final court = state.requestDay.courtOf(_courtId);
    final stillFree = court != null &&
        _optionsFor(state, court).any(
          (option) => option.start == _start && option.isAvailable,
        );
    if (!stillFree) setState(() => _start = null);
  }

  List<StartOption> _optionsFor(
    RequestDayReady state,
    CourtAvailability court,
  ) =>
      state.requestDay.startOptions(
        court,
        durationMinutes: _durationMinutes,
        now: state.now,
      );

  void _continue(CourtAvailability court, ClockTime start) {
    context.push(
      AppRoutes.memberReservationReview,
      extra: OwnRequestReviewArgs(
        courtName: court.courtName,
        request: OwnReservationRequest(
          courtId: court.courtId,
          date: _day,
          startTime: start,
          endTime: SlotRules.endFor(start, _durationMinutes),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RequestDayCubit, RequestDayState>(
      listener: _dropUnavailableStart,
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          CourtDateField(
            label: AppStrings.reservationFormDay,
            value: _day,
            firstDay: _today,
            lastDay: OwnReservationRequest.lastDayFrom(_today),
            onChanged: _setDay,
          ),
          const SizedBox(height: AppSpacing.lg),
          ...switch (state) {
            RequestDayLoading() => const [SkeletonBox(height: 240)],
            RequestDayFailure(:final isOffline) => [
                _LoadError(isOffline: isOffline),
              ],
            RequestDayReady() => _choices(state),
          },
        ],
      ),
    );
  }

  List<Widget> _choices(RequestDayReady state) {
    final courts = state.requestDay.courts;
    if (courts.isEmpty) return const [_NoCourts()];

    final court = state.requestDay.courtOf(_courtId);
    final start = _start;

    return [
      ReservationCourtField(
        courtNamesById: {
          for (final court in courts) court.courtId: court.courtName,
        },
        courtId: court?.courtId,
        onChanged: _setCourt,
      ),
      const SizedBox(height: AppSpacing.lg),
      ReservationDurationField(
        minutes: _durationMinutes,
        onChanged: _setDuration,
      ),
      if (court != null) ...[
        const SizedBox(height: AppSpacing.lg),
        ReservationStartChoices(
          options: _optionsFor(state, court),
          selected: start,
          onSelected: (start) => setState(() => _start = start),
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      AppButton(
        text: AppStrings.reservationFormContinue,
        onPressed: court == null || start == null
            ? null
            : () => _continue(court, start),
      ),
    ];
  }
}

class _LoadError extends StatelessWidget {
  final bool isOffline;

  const _LoadError({required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return InlineErrorCard(
      title: AppStrings.ownRequestErrorTitle,
      message: isOffline
          ? AppStrings.networkErrorMessage
          : AppStrings.ledgerServerErrorMessage,
      onRetry: context.read<RequestDayCubit>().retry,
    );
  }
}

class _NoCourts extends StatelessWidget {
  const _NoCourts();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppStrings.ownRequestNoCourts,
      textAlign: TextAlign.center,
      style: AppTextStyles.bodyLargeMuted,
    );
  }
}
