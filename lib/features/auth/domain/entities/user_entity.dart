//officer app user_entity.dart
// ─────────────────────────────────────────────────────────────
// Pure Dart — zero Flutter or Drift imports.
// Shape mirrors the Laravel API /auth/me response.
//
// FIX: RoleEntity.id and PermissionEntity.id changed from int to
//      String — Nexora API returns ULID strings, not integers.
//      int.parse() on a ULID throws FormatException which was
//      crashing the ProfileBloc silently.
// ─────────────────────────────────────────────────────────────

class RoleEntity {
  final String id;
  final String name;
  final String slug;
  const RoleEntity({required this.id, required this.name, required this.slug});
}

class PermissionEntity {
  final String id;
  final String name;
  final String slug;
  const PermissionEntity({
    required this.id,
    required this.name,
    required this.slug,
  });
}

class OrganizationEntity {
  final String id;
  final String name;

  const OrganizationEntity({
    required this.id,
    required this.name,
  });
}

class UserEntity {
  final String id;
  final String? actorId;
  final String? username;
  final String name;
  final String email;
  final String? phone;
  final bool isActive;
  final DateTime? emailVerifiedAt;
  final RoleEntity? primaryRole;
  final List<RoleEntity> roles;
  final bool hasActiveSubscription;
  final String subscriptionStatus;
  final DateTime? createdAt;
  final String? orgId;
  final String? orgName;
  final String? rootOrgId; // ← ADD

  const UserEntity({
    required this.id,
    this.actorId,
    this.username,
    required this.name,
    required this.email,
    this.phone,
    required this.isActive,
    this.emailVerifiedAt,
    this.primaryRole,
    this.roles = const [],
    required this.hasActiveSubscription,
    required this.subscriptionStatus,
    this.createdAt,
    this.orgId,
    this.orgName,
    this.rootOrgId, // ← ADD
  });

  String get displayName {
    if (name.isNotEmpty) return name;
    if (username != null && username!.isNotEmpty) return username!;
    return email;
  }

  bool hasRole(String roleName) => roles.any((r) => r.name == roleName);
}
