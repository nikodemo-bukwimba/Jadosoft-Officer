// === FILE: lib/features/visit/presentation/bloc/visit_event.dart ===

import 'dart:io';
import '../../domain/usecases/visit_usecases.dart';

abstract class VisitEvent {}

class VisitLoadAllRequested extends VisitEvent {
  /// Pass officer's actorId to filter visits server-side.
  final String? officerActorId;
  VisitLoadAllRequested({this.officerActorId});
}

class VisitLoadOneRequested extends VisitEvent {
  final String id;
  VisitLoadOneRequested(this.id);
}

/// Check-in with optional pending photos to upload after success.
class VisitCheckInRequested extends VisitEvent {
  final CheckInParams params;
  final List<File> pendingPhotos;
  VisitCheckInRequested({required this.params, this.pendingPhotos = const []});
}

/// Check-out to complete a visit.
class VisitCheckOutRequested extends VisitEvent {
  final CheckOutParams params;
  VisitCheckOutRequested(this.params);
}

/// Upload a single photo from the detail page.
class VisitUploadPhotoRequested extends VisitEvent {
  final String visitId;
  final File file;
  final String? caption;
  VisitUploadPhotoRequested({
    required this.visitId,
    required this.file,
    this.caption,
  });
}

class VisitLoadByCustomerRequested extends VisitEvent {
  final String customerId;
  VisitLoadByCustomerRequested(this.customerId);
}

class VisitFormReset extends VisitEvent {}