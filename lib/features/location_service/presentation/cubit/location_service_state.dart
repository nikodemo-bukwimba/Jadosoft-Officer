import 'package:equatable/equatable.dart';
import '../../domain/models/get_current_location_response.dart';

class LocationServiceState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final DateTime? lastSyncAt;
  final bool isGetCurrentLocationLoading;
  final String? getCurrentLocationError;
  final GetCurrentLocationResponse? getCurrentLocationResult;
  final bool isStartTrackingLoading;
  final String? startTrackingError;
  final bool isStopTrackingLoading;
  final String? stopTrackingError;

  const LocationServiceState({
    this.isLoading = false,
    this.errorMessage,
    this.lastSyncAt,
    this.isGetCurrentLocationLoading = false,
    this.getCurrentLocationError,
    this.getCurrentLocationResult,
    this.isStartTrackingLoading = false,
    this.startTrackingError,
    this.isStopTrackingLoading = false,
    this.stopTrackingError,
  });

  LocationServiceState copyWith({
    bool? isLoading,
    String? errorMessage,
    DateTime? lastSyncAt,
    bool? isGetCurrentLocationLoading,
    String? getCurrentLocationError,
    GetCurrentLocationResponse? getCurrentLocationResult,
    bool? isStartTrackingLoading,
    String? startTrackingError,
    bool? isStopTrackingLoading,
    String? stopTrackingError,
  }) {
    return LocationServiceState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      isGetCurrentLocationLoading: isGetCurrentLocationLoading ?? this.isGetCurrentLocationLoading,
      getCurrentLocationError: getCurrentLocationError ?? this.getCurrentLocationError,
      getCurrentLocationResult: getCurrentLocationResult ?? this.getCurrentLocationResult,
      isStartTrackingLoading: isStartTrackingLoading ?? this.isStartTrackingLoading,
      startTrackingError: startTrackingError ?? this.startTrackingError,
      isStopTrackingLoading: isStopTrackingLoading ?? this.isStopTrackingLoading,
      stopTrackingError: stopTrackingError ?? this.stopTrackingError,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, lastSyncAt, isGetCurrentLocationLoading, getCurrentLocationError, getCurrentLocationResult, isStartTrackingLoading, startTrackingError, isStopTrackingLoading, stopTrackingError];
}
