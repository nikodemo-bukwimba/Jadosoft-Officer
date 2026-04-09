// auth_repository_impl.dart
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// FLOW (login & register):
//   1. POST /auth/login (or /register) â†’ get token
//   2. Parse user from login response (if present)
//   3. Save preliminary session (token only) so interceptor works
//   4. GET /auth/me â†’ full user + roles + permissions
//   5. Save final session with everything
//
// Single endpoint for user data: GET /auth/me returns user, roles,
// and permissions in one response. No separate /me/roles call.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/account_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/account_session_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  // â”€â”€ login â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, AccountSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      // â”€â”€ Step 1: Authenticate â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final loginData = await _remote.login(email, password);
      final token = AuthRemoteDataSourceImpl.extractToken(loginData);
      if (token == null) {
        return const Left(ServerFailure('No token received from server'));
      }

      // â”€â”€ Step 2: Save preliminary session so interceptor has token â”€â”€
      final prelimSession = AccountSessionModel(
        token: token,
        user: _placeholderUser(email),
        permissions: const [],
        savedAt: DateTime.now(),
      );
      await _local.saveSession(prelimSession);
      await _local.setActiveAccount(email);

      // â”€â”€ Step 3: Fetch full profile (user + roles + permissions) â”€â”€
      final meResponse = await _remote.getAuthMe();

      // â”€â”€ Step 4: Save final session â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final finalSession = AccountSessionModel(
        token: token,
        user: meResponse.user,
        permissions: meResponse.permissions,
        savedAt: DateTime.now(),
      );
      await _local.saveSession(finalSession);
      await _local.setActiveAccount(meResponse.user.email);

      return Right(finalSession);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ register â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, AccountSession>> register({required String name, required String username, required String email, required String password, required String passwordConfirmation,}) async {
    try {
      // â”€â”€ Step 1: Register â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final registerData = await _remote.register(username: username, email: email, password: password, passwordConfirmation: passwordConfirmation,);

      final token = AuthRemoteDataSourceImpl.extractToken(registerData);
      if (token == null) {
        return const Left(
          ServerFailure('No token received after registration'),
        );
      }

      // â”€â”€ Step 2: Save preliminary session â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final prelimSession = AccountSessionModel(
        token: token,
        user: _placeholderUser(email),
        permissions: const [],
        savedAt: DateTime.now(),
      );
      await _local.saveSession(prelimSession);
      await _local.setActiveAccount(email);

      // â”€â”€ Step 3: Fetch full profile â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final meResponse = await _remote.getAuthMe();

      // â”€â”€ Step 4: Save final session â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final finalSession = AccountSessionModel(
        token: token,
        user: meResponse.user,
        permissions: meResponse.permissions,
        savedAt: DateTime.now(),
      );
      await _local.saveSession(finalSession);
      await _local.setActiveAccount(meResponse.user.email);

      return Right(finalSession);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ logout (active account) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final activeEmail = await _local.getActiveEmail();
      try {
        await _remote.logout();
      } catch (_) {}
      if (activeEmail != null) {
        await _local.removeSession(activeEmail);
      }
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ logout specific account â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, void>> logoutAccount(String email) async {
    try {
      final activeEmail = await _local.getActiveEmail();
      if (activeEmail == email) {
        try {
          await _remote.logout();
        } catch (_) {}
      }
      await _local.removeSession(email);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ getSavedAccounts â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, List<AccountSession>>> getSavedAccounts() async {
    try {
      final sessions = await _local.getAllSessions();
      return Right(sessions);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ getActiveSession â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, AccountSession?>> getActiveSession() async {
    try {
      final session = await _local.getActiveSession();
      return Right(session);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ switchAccount â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  Future<Either<Failure, AccountSession>> switchAccount(String email) async {
    try {
      final sessions = await _local.getAllSessions();
      final target = sessions.where((s) => s.user.email == email).firstOrNull;
      if (target == null) {
        return Left(AuthFailure('No saved session found for $email'));
      }
      await _local.setActiveAccount(email);
      return Right(target);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ refreshSession â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // Re-fetches user + roles + permissions from GET /auth/me.
  @override
  Future<Either<Failure, AccountSession>> refreshSession() async {
    try {
      final current = await _local.getActiveSession();
      if (current == null) {
        return const Left(AuthFailure('No active session to refresh'));
      }

      final meResponse = await _remote.getAuthMe();

      final updated = AccountSessionModel(
        token: current.token,
        user: meResponse.user,
        permissions: meResponse.permissions,
        savedAt: DateTime.now(),
      );
      await _local.saveSession(updated);
      return Right(updated);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(GenericFailure(e.toString()));
    }
  }

  // â”€â”€ Placeholder user â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  UserModel _placeholderUser(String email) => UserModel(
    id: '',
    name: '',
    email: email,
    isActive: false,
    hasActiveSubscription: false,
    subscriptionStatus: 'none',
  );
}


