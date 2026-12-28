import 'package:club_management_app/features/member_profile/data/models/own_profile_model.dart';
import 'package:club_management_app/features/member_profile/domain/entities/own_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the profile with the other members of the family group', () {
    final profile = OwnProfileModel.fromJson(const {
      'memberId': 34,
      'firstName': 'María',
      'lastName': 'Álvarez',
      'dni': '30111222',
      'familyGroupId': 5,
      'familyGroupName': 'Familia Álvarez',
      'familyMembers': [
        {'memberId': 35, 'firstName': 'Juan', 'lastName': 'Álvarez'},
      ],
    });

    expect(
      profile,
      const OwnProfileModel(
        memberId: 34,
        firstName: 'María',
        lastName: 'Álvarez',
        dni: '30111222',
        familyGroupId: 5,
        familyGroupName: 'Familia Álvarez',
        familyMembers: [
          FamilyMember(memberId: 35, firstName: 'Juan', lastName: 'Álvarez'),
        ],
      ),
    );
    expect(profile.hasFamilyGroup, isTrue);
  });

  test('parses a profile without DNI nor family group', () {
    final profile = OwnProfileModel.fromJson(const {
      'memberId': 34,
      'firstName': 'María',
      'lastName': 'Álvarez',
      'dni': null,
      'familyGroupId': null,
      'familyGroupName': null,
      'familyMembers': <dynamic>[],
    });

    expect(profile.dni, isNull);
    expect(profile.hasFamilyGroup, isFalse);
    expect(profile.familyMembers, isEmpty);
  });

  test('a family group without a name is still a family group', () {
    final profile = OwnProfileModel.fromJson(const {
      'memberId': 34,
      'firstName': 'María',
      'lastName': 'Álvarez',
      'dni': '30111222',
      'familyGroupId': 5,
      'familyGroupName': null,
      'familyMembers': <dynamic>[],
    });

    expect(profile.hasFamilyGroup, isTrue);
    expect(profile.familyGroupName, isNull);
  });

  test('a profile without a name breaks the contract', () {
    expect(
      () => OwnProfileModel.fromJson(const {
        'memberId': 34,
        'lastName': 'Álvarez',
        'familyMembers': <dynamic>[],
      }),
      throwsA(isA<TypeError>()),
    );
  });
}
