import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/location_service_service.dart';
import 'location_service_state.dart';
import '../../domain/models/start_tracking_request.dart';
import '../../domain/models/stop_tracking_request.dart';

class LocationServiceCubit extends Cubit<LocationServiceState> {
  final LocationServiceService _service;

  LocationServiceCubit({required LocationServiceService service})
      : _service = service,
        super(const LocationServiceState());

  Future<void> getCurrentLocation() async {
    emit(state.copyWith(isGetCurrentLocationLoading: true, getCurrentLocationError: null));
    final result = await _service.getCurrentLocation();
    result.fold(
      (failure) => emit(state.copyWith(isGetCurrentLocationLoading: false, getCurrentLocationError: failure.toString())),
      (result) {
        emit(state.copyWith(isGetCurrentLocationLoading: false, getCurrentLocationResult: result, lastSyncAt: DateTime.now()));
      },
    );
  }
  Future<void> startTracking(StartTrackingRequest request) async {
    emit(state.copyWith(isStartTrackingLoading: true, startTrackingError: null));
    final result = await _service.startTracking(request);
    result.fold(
      (failure) => emit(state.copyWith(isStartTrackingLoading: false, startTrackingError: failure.toString())),
      (result) {
        emit(state.copyWith(isStartTrackingLoading: false, lastSyncAt: DateTime.now()));
      },
    );
  }
  Future<void> stopTracking(StopTrackingRequest request) async {
    emit(state.copyWith(isStopTrackingLoading: true, stopTrackingError: null));
    final result = await _service.stopTracking(request);
    result.fold(
      (failure) => emit(state.copyWith(isStopTrackingLoading: false, stopTrackingError: failure.toString())),
      (result) {
        emit(state.copyWith(isStopTrackingLoading: false, lastSyncAt: DateTime.now()));
      },
    );
  }
}
