import 'package:dio/dio.dart';
import '../../domain/models/get_current_location_response.dart';
import '../../domain/models/start_tracking_response.dart';
import '../../domain/models/start_tracking_request.dart';
import '../../domain/models/stop_tracking_response.dart';
import '../../domain/models/stop_tracking_request.dart';

class LocationServiceClient {
  final Dio _dio;
  static const int _maxRetries = 3;
  static const int _backoffMs = 2000;

  LocationServiceClient({required Dio dio}) : _dio = dio {
    _dio.options.baseUrl = 'device://gps';
    _dio.options.connectTimeout = const Duration(seconds: 10000);
    _dio.options.receiveTimeout = const Duration(seconds: 10000);
  }



  /// Executes [request] with exponential backoff retry on transient failures.
  Future<Response> _requestWithRetry(
    Future<Response> Function() request,
  ) async {
    int attempt = 0;
    while (true) {
      try {
        attempt++;
        return await request();
      } on DioException catch (e) {
        final isRetryable = e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError ||
            (e.response != null && e.response!.statusCode != null && e.response!.statusCode! >= 500);

        if (!isRetryable || attempt >= _maxRetries) rethrow;

        final delay = _backoffMs * (1 << (attempt - 1));
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }

  Future<GetCurrentLocationResponse> getCurrentLocation() async {
    final response = await _requestWithRetry(
      () => _dio.get('/location'),
    );
    return GetCurrentLocationResponse.fromJson(response.data as Map<String, dynamic>);
  }
  Future<StartTrackingResponse> startTracking(StartTrackingRequest request) async {
    final response = await _requestWithRetry(
      () => _dio.post('/tracking/start', data: request.toJson()),
    );
    return StartTrackingResponse.fromJson(response.data as Map<String, dynamic>);
  }
  Future<StopTrackingResponse> stopTracking(StopTrackingRequest request) async {
    final response = await _requestWithRetry(
      () => _dio.post('/tracking/stop', data: request.toJson()),
    );
    return StopTrackingResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
