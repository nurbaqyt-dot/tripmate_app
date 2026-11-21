import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/app_user.dart';

part 'auth_state.freezed.dart';

/// Authentication state variants used by session restoration and sign-in.
@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.guest() = AuthGuest;
  const factory AuthState.authenticated(AppUser user) = AuthAuthenticated;
  const factory AuthState.error(String message) = AuthError;
}
