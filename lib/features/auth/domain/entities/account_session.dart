// account_session.dart
// ─────────────────────────────────────────────────────────────
// Represents ONE fully authenticated account stored on the device.
// Multiple AccountSessions can exist simultaneously.
// Only one is "active" at a time (tracked by activeAccountKey).
//
// Storage layout in flutter_secure_storage:
//   Key   → "account_{email}"
//   Value → JSON blob of this entity
//   Plus  → "active_account_email" = currently active email
// ─────────────────────────────────────────────────────────────

import 'user_entity.dart';

class AccountSession {
  final String token;
  final UserEntity user;
  final List<PermissionEntity> permissions;
  final DateTime savedAt;

  final OrganizationEntity? organization; // 👈 ADD THIS

  const AccountSession({
    required this.token,
    required this.user,
    required this.permissions,
    required this.savedAt,
    this.organization, // 👈 ADD THIS
  });

  bool isActive(String activeEmail) => user.email == activeEmail;
}
