import 'package:equatable/equatable.dart';

/// Пользователь текущего демонстрационного сеанса.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.isGuest,
    this.phone = '',
    this.isRemote = false,
  });

  final String uid;
  final String name;
  final String email;
  final bool isGuest;
  final String phone;
  final bool isRemote;

  @override
  List<Object?> get props => [uid, name, email, phone, isGuest, isRemote];

  static const AppUser guest = AppUser(
    uid: 'guest',
    name: 'Alex',
    email: 'Guest account',
    phone: '',
    isGuest: true,
  );
}
