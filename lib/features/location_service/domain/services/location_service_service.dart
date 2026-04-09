import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../../data/client/location_service_client.dart';
import '../models/get_current_location_response.dart';
import '../models/start_tracking_response.dart';
import '../models/start_tracking_request.dart';
import '../models/stop_tracking_response.dart';
import '../models/stop_tracking_request.dart';

class LocationServiceService {
  final LocationServiceClient _client;

  LocationServiceService({required LocationServiceClient client}) : _client = client;

  Future<Either<Failure, GetCurrentLocationResponse>> getCurrentLocation() async {
    try {
      final result = await _client.getCurrentLocation();
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  Future<Either<Failure, StartTrackingResponse>> startTracking(StartTrackingRequest request) async {
    try {
      final result = await _client.startTracking(request);
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  Future<Either<Failure, StopTrackingResponse>> stopTracking(StopTrackingRequest request) async {
    try {
      final result = await _client.stopTracking(request);
      return Right(result);
    } on DioException catch (e) {
      return Left(ServerFailure(e.response?.data?.toString() ?? e.message ?? 'Unknown error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
