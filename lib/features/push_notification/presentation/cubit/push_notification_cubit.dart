import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/push_notification_service.dart';
import 'push_notification_state.dart';
import '../../domain/models/register_token_request.dart';
import '../../domain/models/update_preferences_request.dart';

class PushNotificationCubit extends Cubit<PushNotificationState> {
  final PushNotificationService _service;

  PushNotificationCubit({required PushNotificationService service})
      : _service = service,
        super(const PushNotificationState());

  Future<void> registerToken(RegisterTokenRequest request) async {
    emit(state.copyWith(isRegisterTokenLoading: true, registerTokenError: null));
    final result = await _service.registerToken(request);
    result.fold(
      (failure) => emit(state.copyWith(isRegisterTokenLoading: false, registerTokenError: failure.toString())),
      (result) {
        emit(state.copyWith(isRegisterTokenLoading: false, lastSyncAt: DateTime.now()));
      },
    );
  }
  Future<void> getPreferences() async {
    emit(state.copyWith(isGetPreferencesLoading: true, getPreferencesError: null));
    final result = await _service.getPreferences();
    result.fold(
      (failure) => emit(state.copyWith(isGetPreferencesLoading: false, getPreferencesError: failure.toString())),
      (result) {
        emit(state.copyWith(isGetPreferencesLoading: false, getPreferencesResult: result, lastSyncAt: DateTime.now()));
      },
    );
  }
  Future<void> updatePreferences(UpdatePreferencesRequest request) async {
    emit(state.copyWith(isUpdatePreferencesLoading: true, updatePreferencesError: null));
    final result = await _service.updatePreferences(request);
    result.fold(
      (failure) => emit(state.copyWith(isUpdatePreferencesLoading: false, updatePreferencesError: failure.toString())),
      (result) {
        emit(state.copyWith(isUpdatePreferencesLoading: false, lastSyncAt: DateTime.now()));
      },
    );
  }
}
