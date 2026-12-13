import 'package:equatable/equatable.dart';

import '../../../member_profile/domain/entities/own_profile.dart';

sealed class MemberProfileState extends Equatable {
  const MemberProfileState();

  @override
  List<Object?> get props => [];
}

class MemberProfileLoading extends MemberProfileState {
  const MemberProfileLoading();
}

class MemberProfileReady extends MemberProfileState {
  final OwnProfile profile;

  const MemberProfileReady(this.profile);

  @override
  List<Object?> get props => [profile];
}

class MemberProfileFailure extends MemberProfileState {
  final bool isOffline;

  const MemberProfileFailure({required this.isOffline});

  @override
  List<Object?> get props => [isOffline];
}
