// auth_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/account_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/switch_account_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../../../core/context/org_context.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _login;
  final RegisterUseCase _register;
  final LogoutUseCase _logout;
  final LogoutAccountUseCase _logoutAccount;
  final SwitchAccountUseCase _switchAccount;
  final GetActiveSessionUseCase _getActiveSession;
  final GetSavedAccountsUseCase _getSavedAccounts;
  final RefreshSessionUseCase _refreshSession;
  final OrgContext _orgContext;
  final AuthRepository _authRepository;

  AuthBloc({
    required LoginUseCase login,
    required RegisterUseCase register,
    required LogoutUseCase logout,
    required LogoutAccountUseCase logoutAccount,
    required SwitchAccountUseCase switchAccount,
    required GetActiveSessionUseCase getActiveSession,
    required GetSavedAccountsUseCase getSavedAccounts,
    required RefreshSessionUseCase refreshSession,
    required OrgContext orgContext,
    required AuthRepository authRepository,
  })  : _login = login,
        _register = register,
        _logout = logout,
        _logoutAccount = logoutAccount,
        _switchAccount = switchAccount,
        _getActiveSession = getActiveSession,
        _getSavedAccounts = getSavedAccounts,
        _refreshSession = refreshSession,
        _orgContext = orgContext,
        _authRepository = authRepository,
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthLogoutAccountRequested>(_onLogoutAccountRequested);
    on<AuthSwitchAccountRequested>(_onSwitchAccountRequested);
    on<AuthAccountsRefreshRequested>(_onAccountsRefreshRequested);
    on<AuthSessionRefreshRequested>(_onSessionRefreshRequested);
    on<AuthInvitationAcceptRequested>(_onInvitationAcceptRequested);
  }

  // ── Org context helper ────────────────────────────────────────

  Future<void> _applyOrgContext(AccountSession session) async {
    final user = session.user;
    final resolvedOrgId = user.orgId;

    if (resolvedOrgId == null || resolvedOrgId.isEmpty) {
      await _orgContext.clear();
      return;
    }

    final slug = user.primaryRole?.slug.toLowerCase() ?? '';
    final role = slug == 'branch_manager'
        ? OrgRole.branchAdmin
        : slug.contains('officer') || slug == 'junior_officer'
            ? OrgRole.fieldOfficer
            : OrgRole.orgAdmin;

    // rootOrgId from /auth/me is always the true root of the org tree.
    // For root org users: rootOrgId == orgId.
    // For branch users: rootOrgId is the parent root, orgId is the branch.
    final rootId =
        user.rootOrgId?.isNotEmpty == true ? user.rootOrgId! : resolvedOrgId;

    await _orgContext.setRootOrg(
      id: rootId,
      name: user.orgName ?? user.name,
      role: role,
      actorId: user.actorId,
      actorName: user.name,
    );

    // If the user belongs to a branch, also set it as the active branch
    // so effectiveOrgId scopes other features (customers, visits, etc.)
    // to their branch while rootOrgId remains the true root for
    // org-tree-wide queries like promotions.
    if (rootId != resolvedOrgId) {
      await _orgContext.switchBranch(
        branchId: resolvedOrgId,
        branchName: user.orgName,
      );
    }
  }

  List<AccountSession> _ensureActiveIncluded(
    AccountSession active,
    List<AccountSession> accounts,
  ) {
    if (accounts.any((a) => a.user.email == active.user.email)) {
      return accounts;
    }
    return [active, ...accounts];
  }

  // ── Handlers ──────────────────────────────────────────────────

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final sessionResult = await _getActiveSession(NoParams());
    await sessionResult.fold((_) async => emit(AuthUnauthenticated()), (
      session,
    ) async {
      if (session == null) {
        final accountsResult = await _getSavedAccounts(NoParams());
        final saved = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        if (saved.isNotEmpty) {
          emit(AuthNeedsAccountPicker(savedAccounts: saved));
        } else {
          emit(AuthUnauthenticated());
        }
        return;
      }
      final accountsResult = await _getSavedAccounts(NoParams());
      final raw = accountsResult.fold<List<AccountSession>>(
        (_) => <AccountSession>[],
        (List<AccountSession> a) => a,
      );
      await _applyOrgContext(session);
      emit(
        AuthAuthenticated(
          activeSession: session,
          savedAccounts: _ensureActiveIncluded(session, raw),
        ),
      );
    });
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _login(
      LoginParams(email: event.email, password: event.password),
    );
    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (session) async {
        final accountsResult = await _getSavedAccounts(NoParams());
        final raw = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        await _applyOrgContext(session);
        emit(
          AuthAuthenticated(
            activeSession: session,
            savedAccounts: _ensureActiveIncluded(session, raw),
          ),
        );
      },
    );
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _register(
      RegisterParams(
        name: event.name,
        username: event.username,
        email: event.email,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      ),
    );
    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (session) async {
        final accountsResult = await _getSavedAccounts(NoParams());
        final raw = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        await _applyOrgContext(session);
        emit(
          AuthAuthenticated(
            activeSession: session,
            savedAccounts: _ensureActiveIncluded(session, raw),
          ),
        );
      },
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _logout(NoParams());
    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (_) async {
        await _orgContext.clear();
        final accountsResult = await _getSavedAccounts(NoParams());
        final remaining = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        if (remaining.isEmpty) {
          emit(AuthUnauthenticated());
        } else {
          emit(AuthNeedsAccountPicker(savedAccounts: remaining));
        }
      },
    );
  }

  Future<void> _onLogoutAccountRequested(
    AuthLogoutAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _logoutAccount(LogoutAccountParams(event.email));
    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (_) async {
        final accountsResult = await _getSavedAccounts(NoParams());
        final remaining = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        if (remaining.isEmpty) {
          emit(AuthUnauthenticated());
          return;
        }
        final sessionResult = await _getActiveSession(NoParams());
        sessionResult.fold(
          (_) => emit(AuthNeedsAccountPicker(savedAccounts: remaining)),
          (session) {
            if (session == null) {
              emit(AuthNeedsAccountPicker(savedAccounts: remaining));
            } else {
              emit(
                AuthAccountsUpdated(
                  activeSession: session,
                  savedAccounts: _ensureActiveIncluded(session, remaining),
                ),
              );
            }
          },
        );
      },
    );
  }

  Future<void> _onSwitchAccountRequested(
    AuthSwitchAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthSwitching());
    final result = await _switchAccount(SwitchAccountParams(event.email));
    await result.fold(
      (failure) async {
        final sessionResult = await _getActiveSession(NoParams());
        sessionResult.fold((_) => emit(AuthFailureState(failure.message)), (
          session,
        ) {
          if (session == null) {
            emit(AuthUnauthenticated());
          } else {
            emit(AuthFailureState(failure.message));
          }
        });
      },
      (newSession) async {
        final accountsResult = await _getSavedAccounts(NoParams());
        final raw = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        await _applyOrgContext(newSession);
        emit(
          AuthAuthenticated(
            activeSession: newSession,
            savedAccounts: _ensureActiveIncluded(newSession, raw),
          ),
        );
      },
    );
  }

  Future<void> _onAccountsRefreshRequested(
    AuthAccountsRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final sessionResult = await _getActiveSession(NoParams());
    final accountsResult = await _getSavedAccounts(NoParams());
    sessionResult.fold((_) => emit(AuthUnauthenticated()), (session) {
      if (session == null) {
        final saved = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        if (saved.isNotEmpty) {
          emit(AuthNeedsAccountPicker(savedAccounts: saved));
        } else {
          emit(AuthUnauthenticated());
        }
        return;
      }
      final raw = accountsResult.fold<List<AccountSession>>(
        (_) => <AccountSession>[],
        (List<AccountSession> a) => a,
      );
      emit(
        AuthAccountsUpdated(
          activeSession: session,
          savedAccounts: _ensureActiveIncluded(session, raw),
        ),
      );
    });
  }

  Future<void> _onSessionRefreshRequested(
    AuthSessionRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _refreshSession(NoParams());
    await result.fold(
      (failure) async => emit(AuthFailureState(failure.message)),
      (session) async {
        final accountsResult = await _getSavedAccounts(NoParams());
        final raw = accountsResult.fold<List<AccountSession>>(
          (_) => <AccountSession>[],
          (List<AccountSession> a) => a,
        );
        await _applyOrgContext(session);
        emit(
          AuthAuthenticated(
            activeSession: session,
            savedAccounts: _ensureActiveIncluded(session, raw),
          ),
        );
      },
    );
  }

  // ── Invitation acceptance ─────────────────────────────────────
  // DELIBERATELY does NOT emit AuthLoading — the page owns its own
  // loading spinner via local StatefulWidget state (_accepting flag).
  // This prevents the global UI from locking up on 500/404 errors.
  //
  // States emitted:
  //   AuthInvitationAccepted  → page shows success snackbar, then
  //                             session refresh → AuthAuthenticated
  //                             → router navigates away.
  //   AuthInvitationFailed    → page shows error inline and re-enables
  //                             the button. No global state disruption.
  Future<void> _onInvitationAcceptRequested(
    AuthInvitationAcceptRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _authRepository.acceptInvitation(event.token);

    await result.fold(
      // ── Failure: emit dedicated failure state (not AuthFailureState)
      // so only PendingActivationPage reacts, not other listeners.
      (failure) async => emit(AuthInvitationFailed(failure.message)),

      // ── Success
      (membership) async {
        final orgName =
            (membership['organization']?['name'] as String?) ?? 'Organization';

        // Step 1: notify the page.
        emit(AuthInvitationAccepted(orgName: orgName));

        // Step 2: refresh session → /auth/me now returns the org context
        // → _applyOrgContext sets the org → router sees AuthAuthenticated
        // with a valid org and navigates away from PendingActivationPage.
        final refreshResult = await _refreshSession(NoParams());
        await refreshResult.fold(
          (failure) async => emit(AuthInvitationFailed(failure.message)),
          (session) async {
            final accountsResult = await _getSavedAccounts(NoParams());
            final raw = accountsResult.fold<List<AccountSession>>(
              (_) => <AccountSession>[],
              (List<AccountSession> a) => a,
            );
            await _applyOrgContext(session);
            emit(
              AuthAuthenticated(
                activeSession: session,
                savedAccounts: _ensureActiveIncluded(session, raw),
              ),
            );
          },
        );
      },
    );
  }
}
