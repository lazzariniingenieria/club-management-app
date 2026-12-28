import '../../domain/entities/own_reservation_request.dart';

class OwnRequestReviewArgs {
  final OwnReservationRequest request;
  final String courtName;

  const OwnRequestReviewArgs({required this.request, required this.courtName});
}
