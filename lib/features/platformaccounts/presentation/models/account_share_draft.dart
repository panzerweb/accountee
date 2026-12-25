/// A snapshot of validated form values. Sharing this never saves the account.
/// Recovery codes intentionally have no place in a share draft.
class AccountShareDraft {
  const AccountShareDraft({
    required this.platformName,
    required this.holderId,
    required this.password,
    this.username,
    this.email,
  });
  final String platformName;
  final int holderId;
  final String? username;
  final String? email;
  final String password;
}
