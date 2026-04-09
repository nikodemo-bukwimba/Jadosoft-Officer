// register_usecase.dart  [R5 — Two-Gate Input Validation]
// ─────────────────────────────────────────────────────────────
// Security gate for registration. Validates before any network call.
// Mirrors the validation the Laravel backend also enforces (R8).
//
// API contract (POST /api/v1/auth/register):
//   username             — required, 3–50 chars
//   email                — required, valid email
//   password             — required, min 8 chars
//   password_confirmation — required, must match password
// ─────────────────────────────────────────────────────────────

import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/account_session.dart';
import '../repositories/auth_repository.dart';

class RegisterParams {
  final String name;      // display name — stored locally for UX
  final String username;  // sent to API — auto-generated from name
  final String email;
  final String password;
  final String passwordConfirmation;

  const RegisterParams({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });
}

class RegisterUseCase implements UseCase<AccountSession, RegisterParams> {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  @override
  Future<Either<Failure, AccountSession>> call(RegisterParams p) async {
    // ── Security gate (R5) ──────────────────────────────────
    final usernameTrimmed = p.username.trim();
    final emailTrimmed = p.email.trim().toLowerCase();

    if (p.name.trim().isEmpty) {
      return const Left(ValidationFailure('Full name is required'));
    }
    if (usernameTrimmed.isEmpty || usernameTrimmed.length < 3) {
      return const Left(ValidationFailure('Username is too short'));
    }
    if (usernameTrimmed.length > 50) {
      return const Left(ValidationFailure('Username is too long'));
    }
    if (emailTrimmed.isEmpty) {
      return const Left(ValidationFailure('Email is required'));
    }
    if (!_isValidEmail(emailTrimmed)) {
      return const Left(ValidationFailure('Enter a valid email address'));
    }
    if (p.password.isEmpty) {
      return const Left(ValidationFailure('Password is required'));
    }
    if (p.password.length < 8) {
      return const Left(
        ValidationFailure('Password must be at least 8 characters'),
      );
    }
    if (p.password != p.passwordConfirmation) {
      return const Left(ValidationFailure('Passwords do not match'));
    }

    return _repository.register(
      name: p.name.trim(),
      username: usernameTrimmed,
      email: emailTrimmed,
      password: p.password,
      passwordConfirmation: p.passwordConfirmation,
    );
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(email);
}