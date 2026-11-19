/// Учебная запись на этом устройстве. Firebase заменит её на этапе 19.
class LocalAccount {
  const LocalAccount({
    required this.uid,
    required this.name,
    required this.email,
    required this.passwordSalt,
    required this.passwordHash,
  });

  final String uid;
  final String name;
  final String email;
  final String passwordSalt;
  final String passwordHash;
}
