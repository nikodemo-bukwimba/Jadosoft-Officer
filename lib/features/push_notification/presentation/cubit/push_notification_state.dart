import 'package:equatable/equatable.dart';
import '../../domain/models/get_preferences_response.dart';

class PushNotificationState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final DateTime? lastSyncAt;
  final bool isRegisterTokenLoading;
  final String? registerTokenError;
  final bool isGetPreferencesLoading;
  final String? getPreferencesError;
  final GetPreferencesResponse? getPreferencesResult;
  final bool isUpdatePreferencesLoading;
  final String? updatePreferencesError;

  const PushNotificationState({
    this.isLoading = false,
    this.errorMessage,
    this.lastSyncAt,
    this.isRegisterTokenLoading = false,
    this.registerTokenError,
    this.isGetPreferencesLoading = false,
    this.getPreferencesError,
    this.getPreferencesResult,
    this.isUpdatePreferencesLoading = false,
    this.updatePreferencesError,
  });

  PushNotificationState copyWith({
    bool? isLoading,
    String? errorMessage,
    DateTime? lastSyncAt,
    bool? isRegisterTokenLoading,
    String? registerTokenError,
    bool? isGetPreferencesLoading,
    String? getPreferencesError,
    GetPreferencesResponse? getPreferencesResult,
    bool? isUpdatePreferencesLoading,
    String? updatePreferencesError,
  }) {
    return PushNotificationState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      isRegisterTokenLoading: isRegisterTokenLoading ?? this.isRegisterTokenLoading,
      registerTokenError: registerTokenError ?? this.registerTokenError,
      isGetPreferencesLoading: isGetPreferencesLoading ?? this.isGetPreferencesLoading,
      getPreferencesError: getPreferencesError ?? this.getPreferencesError,
      getPreferencesResult: getPreferencesResult ?? this.getPreferencesResult,
      isUpdatePreferencesLoading: isUpdatePreferencesLoading ?? this.isUpdatePreferencesLoading,
      updatePreferencesError: updatePreferencesError ?? this.updatePreferencesError,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, lastSyncAt, isRegisterTokenLoading, registerTokenError, isGetPreferencesLoading, getPreferencesError, getPreferencesResult, isUpdatePreferencesLoading, updatePreferencesError];
}
