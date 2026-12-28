import 'package:equatable/equatable.dart';

import '../../domain/entities/request_day.dart';

sealed class RequestDayState extends Equatable {
  const RequestDayState();

  @override
  List<Object?> get props => [];
}

class RequestDayLoading extends RequestDayState {
  const RequestDayLoading();
}

class RequestDayReady extends RequestDayState {
  final RequestDay requestDay;
  final DateTime now;

  const RequestDayReady(this.requestDay, {required this.now});

  @override
  List<Object?> get props => [requestDay, now];
}

class RequestDayFailure extends RequestDayState {
  final bool isOffline;

  const RequestDayFailure({required this.isOffline});

  @override
  List<Object?> get props => [isOffline];
}
