import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/create_notification_inbox_usecase.dart';
import '../../domain/usecases/delete_notification_inbox_usecase.dart';
import '../../domain/usecases/get_notification_inbox_usecase.dart';
import '../../domain/usecases/get_all_notification_inbox_usecase.dart';
import '../../domain/usecases/update_notification_inbox_usecase.dart';
import 'notification_inbox_event.dart';
import 'notification_inbox_state.dart';

class NotificationInboxBloc extends Bloc<NotificationInboxEvent, NotificationInboxState> {
  final GetAllNotificationInboxUseCase  getAllUseCase;
  final GetNotificationInboxUseCase     getUseCase;
  final CreateNotificationInboxUseCase  createUseCase;
  final UpdateNotificationInboxUseCase  updateUseCase;
  final DeleteNotificationInboxUseCase  deleteUseCase;

  NotificationInboxBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
  }) : super(NotificationInboxInitial()) {
    on<NotificationInboxLoadAllRequested>(_onLoadAll);
    on<NotificationInboxLoadOneRequested>(_onLoadOne);
    on<NotificationInboxCreateRequested>(_onCreate);
    on<NotificationInboxUpdateRequested>(_onUpdate);
    on<NotificationInboxDeleteRequested>(_onDelete);
    on<NotificationInboxFormReset>((_, emit) => emit(NotificationInboxInitial()));
  }

  Future<void> _onLoadAll(
      NotificationInboxLoadAllRequested event, Emitter<NotificationInboxState> emit) async {
    emit(NotificationInboxLoading());
    final result = await getAllUseCase(NoParams());
    result.fold(
      (f) => emit(NotificationInboxFailure(f.message)),
      (items) => items.isEmpty
          ? emit(NotificationInboxEmpty())
          : emit(NotificationInboxListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
      NotificationInboxLoadOneRequested event, Emitter<NotificationInboxState> emit) async {
    emit(NotificationInboxLoading());
    final result = await getUseCase(GetNotificationInboxParams(id: event.id));
    result.fold(
      (f) => emit(NotificationInboxFailure(f.message)),
      (item) => emit(NotificationInboxDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
      NotificationInboxCreateRequested event, Emitter<NotificationInboxState> emit) async {
    emit(NotificationInboxLoading());
    final result = await createUseCase(event.params);
    result.fold(
      (f) => emit(NotificationInboxFailure(f.message)),
      (_) => emit(NotificationInboxOperationSuccess('NotificationInbox created successfully')),
    );
  }

  Future<void> _onUpdate(
      NotificationInboxUpdateRequested event, Emitter<NotificationInboxState> emit) async {
    emit(NotificationInboxLoading());
    final result = await updateUseCase(UpdateNotificationInboxParams(entity: event.entity));
    result.fold(
      (f) => emit(NotificationInboxFailure(f.message)),
      (_) => emit(NotificationInboxOperationSuccess('NotificationInbox updated successfully')),
    );
  }

  Future<void> _onDelete(
      NotificationInboxDeleteRequested event, Emitter<NotificationInboxState> emit) async {
    emit(NotificationInboxLoading());
    final result = await deleteUseCase(DeleteNotificationInboxParams(id: event.id));
    result.fold(
      (f) => emit(NotificationInboxFailure(f.message)),
      (_) => emit(NotificationInboxOperationSuccess('NotificationInbox deleted successfully')),
    );
  }
}
