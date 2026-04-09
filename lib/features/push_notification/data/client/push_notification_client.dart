import 'package:dio/dio.dart';
import '../../domain/models/register_token_response.dart';
import '../../domain/models/register_token_request.dart';
import '../../domain/models/get_preferences_response.dart';
import '../../domain/models/update_preferences_response.dart';
import '../../domain/models/update_preferences_request.dart';

class PushNotificationClient {
  final Dio _dio;
  static const int _maxRetries = 2;
  static const int _backoffMs = 500;

  PushNotificationClient({required Dio dio}) : _dio = dio {
    _dio.options.baseUrl = 'https://fcm.googleapis.com/v1';
    _dio.options.connectTimeout = const Duration(seconds: 15000);
    _dio.options.receiveTimeout = const Duration(seconds: 15000);
  }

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
            (e.response != null &&
                e.response!.statusCode != null &&
                e.response!.statusCode! >= 500);
        if (!isRetryable || attempt >= _maxRetries) rethrow;
        final delay = _backoffMs * (1 << (attempt - 1));
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }

  Future<RegisterTokenResponse> registerToken(RegisterTokenRequest request) async {
    final response = await _requestWithRetry(
      () => _dio.post('/devices', data: request.toJson()),
    );
    return RegisterTokenResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<GetPreferencesResponse> getPreferences() async {
    final response = await _requestWithRetry(
      () => _dio.get('/preferences'),
    );
    return GetPreferencesResponse.fromJson(response.data as Map<String, dynamic>);
  }

  /// PATCH /preferences — update notification preference toggles.
  Future<UpdatePreferencesResponse> updatePreferences(
    UpdatePreferencesRequest request,
  ) async {
    final response = await _requestWithRetry(
      () => _dio.patch('/preferences', data: request.toJson()),
    );
    return UpdatePreferencesResponse.fromJson(response.data as Map<String, dynamic>);
  }
}