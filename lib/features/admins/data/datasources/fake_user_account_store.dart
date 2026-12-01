import '../../../../core/errors/exceptions.dart';

enum FakeAccountRole { admin, member }

class FakeUserAccount {
  final int id;
  final String dni;
  final String? email;
  final int? memberId;
  final FakeAccountRole role;
  final bool isActive;

  const FakeUserAccount({
    required this.id,
    required this.dni,
    required this.role,
    required this.isActive,
    this.email,
    this.memberId,
  });

  bool get isAdmin => role == FakeAccountRole.admin;

  FakeUserAccount withDni(String dni) {
    return FakeUserAccount(
      id: id,
      dni: dni,
      email: email,
      memberId: memberId,
      role: role,
      isActive: isActive,
    );
  }

  FakeUserAccount withRole(FakeAccountRole role, {required bool isActive}) {
    return FakeUserAccount(
      id: id,
      dni: dni,
      email: email,
      memberId: memberId,
      role: role,
      isActive: isActive,
    );
  }
}

class FakeUserAccountStore {
  FakeUserAccountStore() : _accounts = [...seeded];

  final List<FakeUserAccount> _accounts;
  final Set<int> _inactiveMemberIds = {};

  static const List<FakeUserAccount> seeded = [
    FakeUserAccount(
      id: 2,
      dni: '11111111',
      role: FakeAccountRole.admin,
      isActive: true,
    ),
    FakeUserAccount(
      id: 3,
      dni: '20000000',
      email: 'juan.alvarez@example.com',
      memberId: 1,
      role: FakeAccountRole.admin,
      isActive: true,
    ),
    FakeUserAccount(
      id: 4,
      dni: '28555666',
      role: FakeAccountRole.admin,
      isActive: false,
    ),
    FakeUserAccount(
      id: 40,
      dni: '20013577',
      memberId: 2,
      role: FakeAccountRole.member,
      isActive: true,
    ),
  ];

  List<FakeUserAccount> get admins =>
      _accounts.where((account) => account.isAdmin).toList();

  List<FakeUserAccount> get all => List.unmodifiable(_accounts);

  FakeUserAccount? byId(int id) =>
      _accounts.where((account) => account.id == id).firstOrNull;

  FakeUserAccount? ofMember(int memberId) =>
      _accounts.where((account) => account.memberId == memberId).firstOrNull;

  bool isActiveMember(int memberId) =>
      !_inactiveMemberIds.contains(memberId);

  void followMemberStatus(int memberId, {required bool isActive}) {
    if (isActive) {
      _inactiveMemberIds.remove(memberId);
    } else {
      _inactiveMemberIds.add(memberId);
    }
    final account = ofMember(memberId);
    if (account == null || account.isAdmin) return;

    save(account.withRole(FakeAccountRole.member, isActive: isActive));
  }

  void followMemberDni(int memberId, String? dni) {
    final account = ofMember(memberId);
    if (account == null || account.isAdmin || account.dni == dni) return;
    if (dni == null) {
      throw ValidationException('member $memberId has an app account');
    }
    if (_accounts.any((other) => other.id != account.id && other.dni == dni)) {
      throw ConflictException('dni $dni is already in use in this club');
    }

    save(account.withDni(dni));
  }

  void save(FakeUserAccount account) {
    final index = _accounts.indexWhere((stored) => stored.id == account.id);
    if (index < 0) {
      _accounts.add(account);
    } else {
      _accounts[index] = account;
    }
  }

  int nextId() {
    var highestId = 0;

    for (final account in _accounts) {
      if (account.id > highestId) highestId = account.id;
    }

    return highestId + 1;
  }
}
