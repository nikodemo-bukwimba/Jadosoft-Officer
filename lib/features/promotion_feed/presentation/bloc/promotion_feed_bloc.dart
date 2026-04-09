import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/create_promotion_feed_usecase.dart';
import '../../domain/usecases/delete_promotion_feed_usecase.dart';
import '../../domain/usecases/get_promotion_feed_usecase.dart';
import '../../domain/usecases/get_all_promotion_feed_usecase.dart';
import '../../domain/usecases/update_promotion_feed_usecase.dart';
import 'promotion_feed_event.dart';
import 'promotion_feed_state.dart';

class PromotionFeedBloc extends Bloc<PromotionFeedEvent, PromotionFeedState> {
  final GetAllPromotionFeedUseCase  getAllUseCase;
  final GetPromotionFeedUseCase     getUseCase;
  final CreatePromotionFeedUseCase  createUseCase;
  final UpdatePromotionFeedUseCase  updateUseCase;
  final DeletePromotionFeedUseCase  deleteUseCase;

  PromotionFeedBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
  }) : super(PromotionFeedInitial()) {
    on<PromotionFeedLoadAllRequested>(_onLoadAll);
    on<PromotionFeedLoadOneRequested>(_onLoadOne);
    on<PromotionFeedCreateRequested>(_onCreate);
    on<PromotionFeedUpdateRequested>(_onUpdate);
    on<PromotionFeedDeleteRequested>(_onDelete);
    on<PromotionFeedFormReset>((_, emit) => emit(PromotionFeedInitial()));
  }

  Future<void> _onLoadAll(
      PromotionFeedLoadAllRequested event, Emitter<PromotionFeedState> emit) async {
    emit(PromotionFeedLoading());
    final result = await getAllUseCase(NoParams());
    result.fold(
      (f) => emit(PromotionFeedFailure(f.message)),
      (items) => items.isEmpty
          ? emit(PromotionFeedEmpty())
          : emit(PromotionFeedListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
      PromotionFeedLoadOneRequested event, Emitter<PromotionFeedState> emit) async {
    emit(PromotionFeedLoading());
    final result = await getUseCase(GetPromotionFeedParams(id: event.id));
    result.fold(
      (f) => emit(PromotionFeedFailure(f.message)),
      (item) => emit(PromotionFeedDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
      PromotionFeedCreateRequested event, Emitter<PromotionFeedState> emit) async {
    emit(PromotionFeedLoading());
    final result = await createUseCase(event.params);
    result.fold(
      (f) => emit(PromotionFeedFailure(f.message)),
      (_) => emit(PromotionFeedOperationSuccess('PromotionFeed created successfully')),
    );
  }

  Future<void> _onUpdate(
      PromotionFeedUpdateRequested event, Emitter<PromotionFeedState> emit) async {
    emit(PromotionFeedLoading());
    final result = await updateUseCase(UpdatePromotionFeedParams(entity: event.entity));
    result.fold(
      (f) => emit(PromotionFeedFailure(f.message)),
      (_) => emit(PromotionFeedOperationSuccess('PromotionFeed updated successfully')),
    );
  }

  Future<void> _onDelete(
      PromotionFeedDeleteRequested event, Emitter<PromotionFeedState> emit) async {
    emit(PromotionFeedLoading());
    final result = await deleteUseCase(DeletePromotionFeedParams(id: event.id));
    result.fold(
      (f) => emit(PromotionFeedFailure(f.message)),
      (_) => emit(PromotionFeedOperationSuccess('PromotionFeed deleted successfully')),
    );
  }
}
