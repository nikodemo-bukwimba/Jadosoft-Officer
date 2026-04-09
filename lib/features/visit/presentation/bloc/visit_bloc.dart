// === FILE: lib/features/visit/presentation/bloc/visit_bloc.dart ===
// Officer App version — admin-only events (Review, Flag, Unflag) removed.
// deleteUseCase removed — officers cannot delete visits.

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/services/visit_domain_service.dart';
import '../../domain/usecases/create_visit_usecase.dart';
import '../../domain/usecases/get_visit_usecase.dart';
import '../../domain/usecases/get_all_visit_usecase.dart';
import '../../domain/usecases/update_visit_usecase.dart';
import 'visit_event.dart';
import 'visit_state.dart';

class VisitBloc extends Bloc<VisitEvent, VisitState> {
  final GetAllVisitUseCase getAllUseCase;
  final GetVisitUseCase    getUseCase;
  final CreateVisitUseCase createUseCase;
  final UpdateVisitUseCase updateUseCase;
  final VisitDomainService domainService;
  // DeleteVisitUseCase — omitted. Officers cannot delete visits.
  // VisitReviewRequested / VisitFlagRequested / VisitUnflagRequested — admin only.

  VisitBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.domainService,
  }) : super(VisitInitial()) {
    on<VisitLoadAllRequested>(_onLoadAll);
    on<VisitLoadOneRequested>(_onLoadOne);
    on<VisitCreateRequested>(_onCreate);   // → check-in
    on<VisitUpdateRequested>(_onUpdate);   // → check-out
    on<VisitFormReset>((_, emit) => emit(VisitInitial()));
  }

  Future<void> _onLoadAll(
    VisitLoadAllRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await getAllUseCase(NoParams());
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (items) =>
          items.isEmpty ? emit(VisitEmpty()) : emit(VisitListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
    VisitLoadOneRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await getUseCase(GetVisitParams(id: event.id));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(VisitDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
    VisitCreateRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await createUseCase(event.params);
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(VisitOperationSuccess('Checked in successfully', updatedItem: item)),
    );
  }

  Future<void> _onUpdate(
    VisitUpdateRequested event,
    Emitter<VisitState> emit,
  ) async {
    emit(VisitLoading());
    final result = await updateUseCase(UpdateVisitParams(entity: event.entity));
    result.fold(
      (f) => emit(VisitFailure(f.message)),
      (item) => emit(VisitOperationSuccess('Visit completed successfully', updatedItem: item)),
    );
  }
}