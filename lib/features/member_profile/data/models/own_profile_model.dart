import '../../domain/entities/own_profile.dart';

class OwnProfileModel extends OwnProfile {
  const OwnProfileModel({
    required super.memberId,
    required super.firstName,
    required super.lastName,
    super.dni,
    super.familyGroupId,
    super.familyGroupName,
    super.familyMembers,
  });

  static const String _memberIdKey = 'memberId';
  static const String _firstNameKey = 'firstName';
  static const String _lastNameKey = 'lastName';
  static const String _dniKey = 'dni';
  static const String _familyGroupIdKey = 'familyGroupId';
  static const String _familyGroupNameKey = 'familyGroupName';
  static const String _familyMembersKey = 'familyMembers';

  factory OwnProfileModel.fromJson(Map<String, dynamic> json) {
    return OwnProfileModel(
      memberId: (json[_memberIdKey] as num).toInt(),
      firstName: json[_firstNameKey] as String,
      lastName: json[_lastNameKey] as String,
      dni: json[_dniKey] as String?,
      familyGroupId: (json[_familyGroupIdKey] as num?)?.toInt(),
      familyGroupName: json[_familyGroupNameKey] as String?,
      familyMembers: [
        for (final row in (json[_familyMembersKey] as List<dynamic>)
            .cast<Map<String, dynamic>>())
          _familyMemberFromJson(row),
      ],
    );
  }

  static FamilyMember _familyMemberFromJson(Map<String, dynamic> json) {
    return FamilyMember(
      memberId: (json[_memberIdKey] as num).toInt(),
      firstName: json[_firstNameKey] as String,
      lastName: json[_lastNameKey] as String,
    );
  }
}
