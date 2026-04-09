import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../models/app_notification_model.dart';

abstract class NotificationInboxRemoteDataSource {
  Future<List<AppNotificationModel>> getAll();
  Future<AppNotificationModel>       getById(String id);
  Future<AppNotificationModel>       create(Map<String, dynamic> data);
  Future<AppNotificationModel>       update(String id, Map<String, dynamic> data);
  Future<void>                delete(String id);
}

class NotificationInboxRemoteDataSourceImpl implements NotificationInboxRemoteDataSource {
  final Dio _dio;
  NotificationInboxRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<AppNotificationModel>> getAll() async {
    try {
      final response = await _dio.get('');
      final data = response.data as List;
      return data
          .map((e) => AppNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<AppNotificationModel> getById(String id) async {
    try {
      final response = await _dio.get('/$id');
      return AppNotificationModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<AppNotificationModel> create(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('', data: data);
      return AppNotificationModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<AppNotificationModel> update(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/$id', data: data);
      return AppNotificationModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.delete('/$id');
    } on DioException catch (e) {
      throw ServerException(_msg(e), statusCode: e.response?.statusCode);
    }
  }

  String _msg(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return 'An error occurred. Please try again.';
  }
}
