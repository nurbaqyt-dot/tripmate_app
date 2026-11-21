class LocalAccountModel {
  const LocalAccountModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordSalt,
    required this.passwordHash,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String passwordSalt;
  final String passwordHash;
}
