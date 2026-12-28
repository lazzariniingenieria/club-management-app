import 'package:equatable/equatable.dart';

sealed class SendRequestState extends Equatable {
  const SendRequestState();

  @override
  List<Object?> get props => [];
}

class SendRequestIdle extends SendRequestState {
  const SendRequestIdle();
}

class SendRequestInProgress extends SendRequestState {
  const SendRequestInProgress();
}

class SendRequestSent extends SendRequestState {
  const SendRequestSent();
}

class SendRequestSlotLost extends SendRequestState {
  final String message;

  const SendRequestSlotLost(this.message);

  @override
  List<Object?> get props => [message];
}

class SendRequestFailure extends SendRequestState {
  final String message;

  const SendRequestFailure(this.message);

  @override
  List<Object?> get props => [message];
}
