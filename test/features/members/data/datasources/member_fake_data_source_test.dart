import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/features/admin/data/datasources/admin_summary_fake_data_source.dart';
import 'package:club_management_app/features/admins/data/datasources/fake_user_account_store.dart';
import 'package:club_management_app/features/members/data/datasources/member_fake_data_source.dart';
import 'package:club_management_app/features/members/domain/entities/member.dart';
import 'package:club_management_app/features/members/domain/entities/member_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final roster = MemberFakeDataSource.roster;

  int countWhere(bool Function(Member member) test) =>
      roster.where(test).length;

  test('seeds a club small enough to scroll end to end while developing', () {
    expect(roster, hasLength(MemberFakeDataSource.totalMembers));
    expect(MemberFakeDataSource.totalMembers, lessThan(60));
  });

  test('splits the roster across both status axes', () {
    expect(
      countWhere((member) => member.isActive),
      MemberFakeDataSource.activeMembers,
    );
    expect(
      countWhere((member) => !member.isActive),
      MemberFakeDataSource.inactiveMembers,
    );
    expect(
      countWhere((member) => member.isOverdue),
      MemberFakeDataSource.overdueMembers,
    );
  });

  test('never marks an inactive member as overdue', () {
    expect(countWhere((member) => !member.isActive && member.isOverdue), 0);
  });

  test('gives every seeded member a distinct name and dni', () {
    expect(
        roster.map((member) => member.dni).toSet(), hasLength(roster.length));
    expect(
      roster.map((member) => member.fullName).toSet(),
      hasLength(roster.length),
    );
  });

  test('keeps the home counters and the roster telling the same story', () {
    const summary = AdminSummaryFakeDataSource.summary;

    expect(summary.activeMembers, countWhere((member) => member.isActive));
    expect(summary.overdueMembers, countWhere((member) => member.isOverdue));
  });

  group('writes against the in-memory club', () {
    MemberFakeDataSource buildDataSource() =>
        MemberFakeDataSource(latency: Duration.zero);

    const newMember = MemberDraft(
      firstName: 'Ana',
      lastName: 'Nueva',
      dni: '99999999',
    );

    test('a created member joins the club without touching the seed', () async {
      final dataSource = buildDataSource();

      await dataSource.createMember(newMember);

      expect(
        await dataSource.fetchMembers(),
        hasLength(MemberFakeDataSource.totalMembers + 1),
      );
      expect(roster, hasLength(MemberFakeDataSource.totalMembers));
    });

    test('a dni another member already uses is rejected, as the API does', () {
      final dataSource = buildDataSource();

      expect(
        dataSource.createMember(
          MemberDraft(
            firstName: 'Ana',
            lastName: 'Nueva',
            dni: roster.first.dni!,
          ),
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('two members without a dni do not collide, as in the API', () async {
      final dataSource = buildDataSource();
      const ana = MemberDraft(firstName: 'Ana', lastName: 'Nueva', dni: '');
      const eva = MemberDraft(firstName: 'Eva', lastName: 'Nueva', dni: '');

      await dataSource.createMember(ana);
      await dataSource.createMember(eva);

      expect(
        await dataSource.fetchMembers(),
        hasLength(MemberFakeDataSource.totalMembers + 2),
      );
    });

    test('a name another member already uses is rejected, whatever the case',
        () {
      final dataSource = buildDataSource();
      final taken = roster.first;

      expect(
        dataSource.createMember(
          MemberDraft(
            firstName: taken.firstName.toUpperCase(),
            lastName: taken.lastName.toLowerCase(),
            dni: '99999999',
          ),
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('a member keeps their own name when edited', () async {
      final dataSource = buildDataSource();
      final target = roster.first;

      await dataSource.updateMember(
        target.id,
        MemberDraft(
          firstName: target.firstName,
          lastName: target.lastName,
          dni: target.dni!,
          phone: '3498462578',
        ),
      );
      final members = await dataSource.fetchMembers();

      expect(
        members.firstWhere((member) => member.id == target.id).phone,
        '3498462578',
      );
    });

    test('the logical delete keeps the member on the roster', () async {
      final dataSource = buildDataSource();
      final target = roster.first;

      await dataSource.setMemberActive(target.id, isActive: false);
      final members = await dataSource.fetchMembers();

      expect(members, hasLength(MemberFakeDataSource.totalMembers));
      expect(
        members.firstWhere((member) => member.id == target.id).isActive,
        isFalse,
      );
    });
  });

  group('a member with an app account', () {
    const memberWithAccount = 2;
    late FakeUserAccountStore accounts;
    late MemberFakeDataSource source;

    MemberDraft withDni(String dni) =>
        MemberDraft(firstName: 'María', lastName: 'Álvarez', dni: dni);

    setUp(() {
      accounts = FakeUserAccountStore();
      source = MemberFakeDataSource(latency: Duration.zero, accounts: accounts);
    });

    test('takes the new dni into the account', () async {
      await source.updateMember(memberWithAccount, withDni('20099999'));

      expect(accounts.ofMember(memberWithAccount)?.dni, '20099999');
    });

    test('cannot have its dni removed', () {
      expect(
        () => source.updateMember(memberWithAccount, withDni('')),
        throwsA(isA<ValidationException>()),
      );
    });

    test('cannot take the dni of another account', () {
      expect(
        () => source.updateMember(memberWithAccount, withDni('11111111')),
        throwsA(isA<ConflictException>()),
      );
    });

    test('has its account deactivated and reactivated with the member',
        () async {
      await source.setMemberActive(memberWithAccount, isActive: false);
      final deactivated = accounts.ofMember(memberWithAccount)?.isActive;
      await source.setMemberActive(memberWithAccount, isActive: true);

      expect(deactivated, isFalse);
      expect(accounts.ofMember(memberWithAccount)?.isActive, isTrue);
    });
  });
}
