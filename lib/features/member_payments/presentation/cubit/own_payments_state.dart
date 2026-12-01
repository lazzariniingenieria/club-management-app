import 'package:equatable/equatable.dart';

import '../../domain/entities/own_payments.dart';

sealed class OwnPaymentsState extends Equatable {
  const OwnPaymentsState();

  @override
  List<Object?> get props => [];
}

class OwnPaymentsLoading extends OwnPaymentsState {
  const OwnPaymentsLoading();
}

class OwnPaymentsReady extends OwnPaymentsState {
  final OwnPayments ownPayments;
  final DateTime today;

  const OwnPaymentsReady(this.ownPayments, {required this.today});

  @override
  List<Object?> get props => [ownPayments, today];
}

class OwnPaymentsFailure extends OwnPaymentsState {
  final bool isOffline;

  const OwnPaymentsFailure({required this.isOffline});

  @override
  List<Object?> get props => [isOffline];
}
