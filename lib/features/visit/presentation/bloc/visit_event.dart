// === FILE: lib/features/visit/presentation/bloc/visit_event.dart ===
// Officer App version — VisitReviewRequested, VisitFlagRequested,
// VisitUnflagRequested, VisitDeleteRequested removed (admin only).

import '../../domain/entities/visit_entity.dart';
import '../../domain/usecases/create_visit_usecase.dart';

abstract class VisitEvent {}

class VisitLoadAllRequested extends VisitEvent {}

class VisitLoadOneRequested extends VisitEvent {
  final String id;
  VisitLoadOneRequested(this.id);
}

/// Triggers check-in via the PharmaMarketing API.
class VisitCreateRequested extends VisitEvent {
  final CreateVisitParams params;
  VisitCreateRequested(this.params);
}

/// Triggers check-out — updates outcome, GPS, discussion summary.
class VisitUpdateRequested extends VisitEvent {
  final VisitEntity entity;
  VisitUpdateRequested(this.entity);
}

class VisitFormReset extends VisitEvent {}

// VisitDeleteRequested    — removed. Officers cannot delete visits.
// VisitReviewRequested    — removed. Admin-only action.
// VisitFlagRequested      — removed. Admin-only action.
// VisitUnflagRequested    — removed. Admin-only action.
