// profile_repository.dart
import 'package:dartz/dartz.dart';
import 'package:jado_lite/core/error/failures.dart';
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  /// Fetch own profile fresh from API â€” GET /user + GET /me/roles.
  Future<Either<Failure, ProfileEntity>> getOwnProfile();
}

