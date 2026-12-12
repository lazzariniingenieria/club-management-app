import 'package:equatable/equatable.dart';

class FamilyMember extends Equatable {
  final int memberId;
  final String firstName;
  final String lastName;

  const FamilyMember({
    required this.memberId,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [memberId, firstName, lastName];
}

class OwnProfile extends Equatable {
  final int memberId;
  final String firstName;
  final String lastName;
  final String? dni;
  final int? familyGroupId;
  final String? familyGroupName;
  final List<FamilyMember> familyMembers;

  const OwnProfile({
    required this.memberId,
    required this.firstName,
    required this.lastName,
    this.dni,
    this.familyGroupId,
    this.familyGroupName,
    this.familyMembers = const [],
  });

  String get fullName => '$firstName $lastName';

  bool get hasFamilyGroup => familyGroupId != null;

  @override
  List<Object?> get props => [
        memberId,
        firstName,
        lastName,
        dni,
        familyGroupId,
        familyGroupName,
        familyMembers,
      ];
}
