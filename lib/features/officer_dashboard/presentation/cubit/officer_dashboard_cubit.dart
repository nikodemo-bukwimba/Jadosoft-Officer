import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_officer_dashboard_usecase.dart';
import 'officer_dashboard_state.dart';

class OfficerDashboardCubit extends Cubit<OfficerDashboardState> {
  final GetOfficerDashboardUseCase _getProjection;

  OfficerDashboardCubit({required GetOfficerDashboardUseCase getProjection})
      : _getProjection = getProjection,
        super(OfficerDashboardInitial());

  Future<void> load() async {
    emit(OfficerDashboardLoading());
    final result = await _getProjection();
    result.fold(
      (failure) => emit(OfficerDashboardError(failure.toString())),
      (projection) => emit(OfficerDashboardLoaded(projection)),
    );
  }

  Future<void> refresh() => load();
}
