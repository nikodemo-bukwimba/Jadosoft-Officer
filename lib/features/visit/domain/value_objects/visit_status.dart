// === FILE: lib/features/visit/domain/value_objects/visit_status.dart ===
// Real API statuses: in_progress · completed · cancelled
// The admin app's reviewed/flagged/pending states do NOT exist in the API.

import 'package:flutter/material.dart';

enum VisitStatus { inProgress, completed, cancelled }

extension VisitStatusX on VisitStatus {
  String get apiValue => switch (this) {
        VisitStatus.inProgress => 'in_progress',
        VisitStatus.completed => 'completed',
        VisitStatus.cancelled => 'cancelled',
      };

  String get displayName => switch (this) {
        VisitStatus.inProgress => 'In Progress',
        VisitStatus.completed => 'Completed',
        VisitStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        VisitStatus.inProgress => Colors.orange,
        VisitStatus.completed => Colors.green,
        VisitStatus.cancelled => Colors.red,
      };

  IconData get icon => switch (this) {
        VisitStatus.inProgress => Icons.login,
        VisitStatus.completed => Icons.check_circle,
        VisitStatus.cancelled => Icons.cancel,
      };

  static VisitStatus fromString(String? value) => switch (value) {
        'in_progress' => VisitStatus.inProgress,
        'completed' => VisitStatus.completed,
        'cancelled' => VisitStatus.cancelled,
        'reviewed' => VisitStatus.completed,
        'flagged' => VisitStatus.cancelled,
        _ => VisitStatus.inProgress,
      };

  bool get canCheckOut => this == VisitStatus.inProgress;
  bool get canUploadAttachment => this == VisitStatus.inProgress;
}

enum VisitAdminStatus { none, reviewed, flagged }

extension VisitAdminStatusX on VisitAdminStatus {
  static VisitAdminStatus fromString(String? v) => switch (v) {
        'reviewed' => VisitAdminStatus.reviewed,
        'flagged' => VisitAdminStatus.flagged,
        _ => VisitAdminStatus.none,
      };

  Color get color => switch (this) {
        VisitAdminStatus.reviewed => Colors.green,
        VisitAdminStatus.flagged => Colors.red,
        VisitAdminStatus.none => Colors.transparent,
      };

  IconData get icon => switch (this) {
        VisitAdminStatus.reviewed => Icons.check_circle_outline,
        VisitAdminStatus.flagged => Icons.flag_outlined,
        VisitAdminStatus.none => Icons.circle,
      };
}
