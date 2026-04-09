import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../../data/client/push_notification_client.dart';
import '../models/register_token_response.dart';
import '../models/register_token_request.dart';
import '../models/get_preferences_response.dart';
import '../models/update_preferences_response.dart';
import '../models/update_preferences_request.dart';

class PushNotificationService {
  final PushNotificationClient _client;

  PushNotificationService({required PushNotificationClient client}) : _client = client;

  Future<Either<Failure, RegisterTokenResponse>> registerToken(RegisterTokenRequest request) async {
    try {
      final result = await _client.registerToken(request);
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  Future<Either<Failure, GetPreferencesResponse>> getPreferences() async {
    try {
      final result = await _client.getPreferences();
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  Future<Either<Failure, UpdatePreferencesResponse>> updatePreferences(UpdatePreferencesRequest request) async {
    try {
      final result = await _client.updatePreferences(request);
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
