import 'package:equatable/equatable.dart';

/// Пользователь текущего демонстрационного сеанса.
class AppUser extends Equatable {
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

  @override
  List<Object?> get props => [uid, name, email, isGuest];

  static const AppUser guest = AppUser(
    uid: 'guest',
    name: 'Alex',
    email: 'Guest account',
    isGuest: true,
  );
}
