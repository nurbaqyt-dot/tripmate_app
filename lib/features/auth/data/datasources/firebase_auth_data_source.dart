import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/config/firebase_config.dart';
import '../../domain/app_user.dart';
import '../../domain/auth_failure.dart';

/// Firebase email and Google authentication stays inside the data layer.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  Future<void>? _googleInitialization;

  bool get isSignedIn => _auth.currentUser != null;

  Future<AppUser?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await _loadOrCreateProfile(user);
    } on Object catch (error) {
      debugPrint('Could not load the Firebase profile: $error');
      return _toAppUser(user);
    }
  }

  Future<AppUser> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null)
        throw const AuthFailure('Could not create this account.');
      await user.updateDisplayName(name.trim());
      await _writeProfile(user, name: name.trim(), phone: phone.trim());
      await user.reload();
      final refreshedUser = _auth.currentUser ?? user;
      return _toAppUser(
        refreshedUser,
        fallbackName: name,
        fallbackPhone: phone,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null)
        throw const AuthFailure('Could not sign in. Try again.');
      return await _loadOrCreateProfile(user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  Future<AppUser> signInWithGoogle() async {
    try {
      await _initializeGoogleSignIn();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'Google did not return an ID token. Check the setup in README.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user == null)
        throw const AuthFailure('Could not finish Google sign-in.');
      return await _loadOrCreateProfile(user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure('Google sign-in was canceled.');
      }
      debugPrint('Google sign-in failed: ${error.code}');
      throw const AuthFailure(
        'Google sign-in could not start. Check the platform setup.',
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _initializeGoogleSignIn();
      await GoogleSignIn.instance.signOut();
    } on Object catch (error) {
      debugPrint('Google sign-out cleanup failed: $error');
    }
  }

  Future<void> _initializeGoogleSignIn() {
    return _googleInitialization ??= GoogleSignIn.instance.initialize(
      clientId: FirebaseConfig.googleIosClientId.isEmpty
          ? null
          : FirebaseConfig.googleIosClientId,
      serverClientId: FirebaseConfig.googleServerClientId.isEmpty
          ? null
          : FirebaseConfig.googleServerClientId,
    );
  }

  Future<AppUser> _loadOrCreateProfile(User user) async {
    final reference = _firestore.collection('users').doc(user.uid);
    final snapshot = await reference.get();
    final profile = snapshot.data();
    final name = profile?['name'] as String? ?? user.displayName ?? '';
    final phone = profile?['phone'] as String? ?? user.phoneNumber ?? '';
    if (!snapshot.exists) {
      await _writeProfile(user, name: name, phone: phone);
    }
    return _toAppUser(user, fallbackName: name, fallbackPhone: phone);
  }

  Future<void> _writeProfile(
    User user, {
    required String name,
    required String phone,
  }) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.isEmpty ? 'Traveler' : name,
      'email': user.email ?? '',
      'phone': phone,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  AppUser _toAppUser(
    User user, {
    String? fallbackName,
    String fallbackPhone = '',
  }) => AppUser(
    uid: user.uid,
    name: user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : fallbackName?.trim().isNotEmpty == true
        ? fallbackName!.trim()
        : user.email?.split('@').first ?? 'Traveler',
    email: user.email ?? '',
    phone: user.phoneNumber ?? fallbackPhone,
    isGuest: false,
    isRemote: true,
  );

  String _messageFor(FirebaseAuthException error) => switch (error.code) {
    'email-already-in-use' =>
      'An account with this email already exists. Sign in instead.',
    'invalid-email' => 'Type your email address correctly.',
    'weak-password' => 'Use a stronger password for your Firebase account.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Email or password is incorrect.',
    'network-request-failed' => 'Check your connection and try again.',
    'too-many-requests' => 'Too many attempts. Try again later.',
    _ => 'Could not sign in. Try again.',
  };
}
