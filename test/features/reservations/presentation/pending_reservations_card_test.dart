import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/courts/domain/entities/court.dart';
import 'package:club_management_app/features/reservations/domain/entities/reservation.dart';
import 'package:club_management_app/features/reservations/domain/entities/upcoming_reservations.dart';
import 'package:club_management_app/features/reservations/presentation/cubit/pending_reservations_cubit.dart';
import 'package:club_management_app/features/reservations/presentation/cubit/pending_reservations_state.dart';
import 'package:club_management_app/features/reservations/presentation/widgets/pending_reservations_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPendingReservationsCubit extends Mock
    implements PendingReservationsCubit {}

const Court court = Court(
  id: 1,
  name: 'Cancha de Pádel 1',
  openingTime: ClockTime(8, 0),
  closingTime: ClockTime(23, 0),
  isActive: true,
);

UpcomingReservations pendingOf(int count) => UpcomingReservations(
      items: [
        for (var id = 1; id <= count; id++)
          UpcomingReservation(
            reservation: Reservation(
              id: id,
              courtId: 1,
              memberId: 7,
              date: DateTime(2026, 11, 14),
              startTime: const ClockTime(18, 0),
              endTime: const ClockTime(19, 0),
            ),
            court: court,
          ),
      ],
    );

void main() {
  final now = DateTime(2026, 11, 14, 12);
  late MockPendingReservationsCubit cubit;
  late int reviews;

  Future<void> pumpCard(WidgetTester tester, PendingReservationsState state) {
    when(() => cubit.state).thenReturn(state);
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.load()).thenAnswer((_) async {});

    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<PendingReservationsCubit>.value(
            value: cubit,
            child: PendingReservationsCard(onReview: () => reviews++),
          ),
        ),
      ),
    );
  }

  final title = AppStrings.reservationRequestsTitle.toUpperCase();

  setUp(() {
    cubit = MockPendingReservationsCubit();
    reviews = 0;
  });

  testWidgets('shows nothing when the club has no courts', (tester) async {
    await pumpCard(tester, const PendingReservationsHidden());

    expect(find.text(title), findsNothing);
  });

  testWidgets('shows nothing when the club does not load', (tester) async {
    await pumpCard(
      tester,
      const PendingReservationsFailure(isOffline: true, clubFailed: true),
    );

    expect(find.text(title), findsNothing);
    expect(find.text(AppStrings.reservationRequestsErrorTitle), findsNothing);
  });

  testWidgets('shows nothing while loading', (tester) async {
    await pumpCard(tester, const PendingReservationsLoading());

    expect(find.text(title), findsNothing);
    expect(find.text(AppStrings.reservationRequestsErrorTitle), findsNothing);
  });

  testWidgets('shows nothing when there are no requests', (tester) async {
    await pumpCard(tester, PendingReservationsReady(pendingOf(0), now));

    expect(find.text(title), findsNothing);
  });

  testWidgets('a failure offers to retry', (tester) async {
    await pumpCard(
      tester,
      const PendingReservationsFailure(isOffline: true),
    );

    expect(find.text(AppStrings.reservationRequestsErrorTitle), findsOne);
    expect(find.text(AppStrings.networkErrorMessage), findsOne);
    await tester.tap(find.text(AppStrings.retryAction));
    verify(() => cubit.load()).called(1);
  });

  testWidgets('says how many requests wait, and opens them on tap',
      (tester) async {
    await pumpCard(tester, PendingReservationsReady(pendingOf(2), now));

    expect(find.text(title), findsOne);
    expect(find.text(AppStrings.reservationRequestsCount(2)), findsOne);
    await tester.tap(find.text(AppStrings.reservationRequestsReview));
    expect(reviews, 1);
  });

  testWidgets('uses the singular for a single request', (tester) async {
    await pumpCard(tester, PendingReservationsReady(pendingOf(1), now));

    expect(find.text('1 solicitud pendiente'), findsOne);
  });
}
