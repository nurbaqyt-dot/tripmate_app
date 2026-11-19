/// Пользователь текущего демонстрационного сеанса.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.isGuest,
  });

  final String uid;
  final String name;
  final String email;
  final bool isGuest;

  static const AppUser guest = AppUser(
    uid: 'guest',
    name: 'Alex',
    email: 'Guest account',
    isGuest: true,
  );
}
