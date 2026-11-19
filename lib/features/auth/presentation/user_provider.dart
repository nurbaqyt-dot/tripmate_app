import 'package:flutter/foundation.dart';

import '../domain/app_user.dart';

class UserProvider extends ChangeNotifier {
  AppUser _user = AppUser.guest;

  AppUser get user => _user;

  void continueAsGuest() {
    _user = AppUser.guest;
    notifyListeners();
  }

  void useDemoAccount(String email) {
    final cleanEmail = email.trim();
    _user = AppUser(
      uid: 'demo-${cleanEmail.hashCode}',
      name: cleanEmail.split('@').first,
      email: cleanEmail,
      isGuest: false,
    );
    notifyListeners();
  }

  void signOut() {
    continueAsGuest();
  }
}
