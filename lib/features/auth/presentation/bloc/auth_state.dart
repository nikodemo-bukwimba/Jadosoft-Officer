// auth_state.dart
// ─────────────────────────────────────────────────────────────
// States emitted by AuthBloc.
// ─────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import '../../domain/entities/account_session.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any check has run.
class AuthInitial extends AuthState {}

/// Any async operation in progress (login, logout, session refresh).
/// NOT emitted during invitation acceptance — the page has its own spinner.
class AuthLoading extends AuthState {}

/// Account switch animation/transition in progress.
class AuthSwitching extends AuthState {}

/// User is authenticated with an active session.
class AuthAuthenticated extends AuthState {
  final AccountSession activeSession;
  final List<AccountSession> savedAccounts;

  const AuthAuthenticated({
    required this.activeSession,
    required this.savedAccounts,
  });

  @override
  List<Object?> get props => [activeSession.user.email, savedAccounts.length];
}

/// Accounts list changed (e.g. a non-active account was removed).
class AuthAccountsUpdated extends AuthState {
  final AccountSession activeSession;
  final List<AccountSession> savedAccounts;

  const AuthAccountsUpdated({
    required this.activeSession,
    required this.savedAccounts,
  });

  @override
  List<Object?> get props => [activeSession.user.email, savedAccounts.length];
}

/// No authenticated session — navigate to login.
class AuthUnauthenticated extends AuthState {}

/// Active account was logged out but other accounts are saved.
class AuthNeedsAccountPicker extends AuthState {
  final List<AccountSession> savedAccounts;

  const AuthNeedsAccountPicker({required this.savedAccounts});

  @override
  List<Object?> get props => [savedAccounts.length];
}

/// A global error message (login failure, session refresh failure, etc.).
class AuthFailureState extends AuthState {
  final String message;

  const AuthFailureState(this.message);

  @override
  List<Object?> get props => [message];
}

/// Invitation accepted successfully.
/// PendingActivationPage listens for this to stop its local spinner
/// and show a success snackbar. AuthBloc then follows up with
/// AuthAuthenticated which causes the router to navigate away.
class AuthInvitationAccepted extends AuthState {
  final String orgName;
  const AuthInvitationAccepted({required this.orgName});

  @override
  List<Object?> get props => [orgName];
}

/// Invitation acceptance failed (bad token, expired, already used, 500).
/// PendingActivationPage listens for this to stop its local spinner
/// and show an error message inline — without disrupting the global
/// AuthLoading / AuthAuthenticated state machine.
class AuthInvitationFailed extends AuthState {
  final String message;
  const AuthInvitationFailed(this.message);

  @override
  List<Object?> get props => [message];
}
