// === FILE: lib/features/visit/presentation/bloc/visit_state.dart ===

import '../../domain/entities/visit_entity.dart';

abstract class VisitState {}

class VisitInitial extends VisitState {}

class VisitLoading extends VisitState {}

class VisitPhotoUploading extends VisitState {}

class VisitListLoaded extends VisitState {
  final List<VisitEntity> items;
  VisitListLoaded(this.items);
}

class VisitDetailLoaded extends VisitState {
  final VisitEntity item;
  VisitDetailLoaded(this.item);
}

class VisitOperationSuccess extends VisitState {
  final String message;
  final VisitEntity? updatedItem;
  VisitOperationSuccess(this.message, {this.updatedItem});
}

class VisitPhotoUploadSuccess extends VisitState {}

class VisitEmpty extends VisitState {}

class VisitFailure extends VisitState {
  final String message;
  VisitFailure(this.message);
}

class CustomerVisitHistoryLoaded extends VisitState {
  final List<VisitEntity> items;
  final String customerId;
  CustomerVisitHistoryLoaded(this.items, {required this.customerId});
}
