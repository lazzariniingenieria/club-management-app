import '../../../../core/errors/exceptions.dart';
import '../../../family_groups/data/datasources/family_group_remote_data_source.dart';
import '../../../members/data/datasources/member_remote_data_source.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/own_profile.dart';
import '../models/own_profile_model.dart';
import 'own_profile_remote_data_source.dart';

class OwnProfileFakeDataSource implements OwnProfileRemoteDataSource {
  OwnProfileFakeDataSource({
    required MemberRemoteDataSource members,
    required FamilyGroupRemoteDataSource familyGroups,
    required int? Function() currentMemberId,
  })  : _members = members,
        _familyGroups = familyGroups,
        _currentMemberId = currentMemberId;

  final MemberRemoteDataSource _members;
  final FamilyGroupRemoteDataSource _familyGroups;
  final int? Function() _currentMemberId;

  @override
  Future<OwnProfileModel> fetchOwnProfile() async {
    final memberId = _currentMemberId();
    if (memberId == null) {
      throw NotFoundException('the account is not linked to a member');
    }

    final member = await _members.fetchMember(memberId);
    final familyGroupId = member.familyGroupId;
    if (familyGroupId == null) {
      return OwnProfileModel(
        memberId: member.id,
        firstName: member.firstName,
        lastName: member.lastName,
        dni: member.dni,
      );
    }

    final familyGroup = await _familyGroups.fetchGroup(familyGroupId);
    final relatives = [
      for (final other in await _members.fetchMembers())
        if (other.familyGroupId == familyGroupId && other.id != memberId) other,
    ]..sort(_byName);

    return OwnProfileModel(
      memberId: member.id,
      firstName: member.firstName,
      lastName: member.lastName,
      dni: member.dni,
      familyGroupId: familyGroupId,
      familyGroupName: familyGroup.name,
      familyMembers: [
        for (final relative in relatives)
          FamilyMember(
            memberId: relative.id,
            firstName: relative.firstName,
            lastName: relative.lastName,
          ),
      ],
    );
  }

  static int _byName(Member first, Member second) {
    final byLastName = first.lastName.compareTo(second.lastName);

    return byLastName != 0
        ? byLastName
        : first.firstName.compareTo(second.firstName);
  }
}
