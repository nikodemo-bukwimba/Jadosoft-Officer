// Officer app user_model.dart
// ─────────────────────────────────────────────────────────────
// FIX: RoleModel.id and PermissionModel.id changed from int to
//      String to match Nexora API ULID format.
//      Removed int.parse() calls that were throwing FormatException
//      on ULID strings like '01KM3GS6KJ334J2YM356HGC1S9'.
// ─────────────────────────────────────────────────────────────

import '../../domain/entities/user_entity.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    required super.id,
    required super.name,
    required super.slug,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) => RoleModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        // platform_roles has no slug column — fall back to name
        slug: json['slug'] as String? ?? json['name'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'slug': slug};
}

class PermissionModel extends PermissionEntity {
  const PermissionModel({
    required super.id,
    required super.name,
    required super.slug,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) =>
      PermissionModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? json['name'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'slug': slug};
}

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.actorId,
    super.username,
    required super.name,
    required super.email,
    super.phone,
    required super.isActive,
    super.emailVerifiedAt,
    super.primaryRole,
    super.roles,
    required super.hasActiveSubscription,
    required super.subscriptionStatus,
    super.createdAt,
    super.orgId,
    super.orgName,
    super.rootOrgId, // ← ADD
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'] as List<dynamic>? ?? [];
    final roles = rawRoles
        .map((r) => RoleModel.fromJson(r as Map<String, dynamic>))
        .toList();

    RoleModel? primaryRole;
    if (json['primary_role'] != null) {
      primaryRole = RoleModel.fromJson(
        json['primary_role'] as Map<String, dynamic>,
      );
    } else if (roles.isNotEmpty) {
      primaryRole = roles.first;
    }

    final rawName = json['name'] as String? ?? '';
    final rawUsername = json['username'] as String?;
    final effectiveName = rawName.isNotEmpty ? rawName : (rawUsername ?? '');

    return UserModel(
      id: json['id'].toString(),
      actorId: json['actor_id']?.toString(),
      username: rawUsername,
      name: effectiveName,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      orgId: json['org_id']?.toString(),
      orgName: json['org_name'] as String?,
      rootOrgId: json['root_org_id']?.toString(), // ← ADD
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['status'] == 'active',
      hasActiveSubscription: json['has_active_subscription'] == true ||
          json['has_active_subscription'] == 1,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.tryParse(json['email_verified_at'].toString())
          : null,
      primaryRole: primaryRole,
      roles: roles,
      subscriptionStatus: json['subscription_status'] as String? ?? 'none',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'actor_id': actorId,
        'username': username,
        'name': name,
        'email': email,
        'phone': phone,
        'org_id': orgId,
        'org_name': orgName,
        'root_org_id': rootOrgId, // ← ADD
        'is_active': isActive,
        'email_verified_at': emailVerifiedAt?.toIso8601String(),
        'primary_role': primaryRole == null
            ? null
            : RoleModel(
                id: primaryRole!.id,
                name: primaryRole!.name,
                slug: primaryRole!.slug,
              ).toJson(),
        'roles': roles
            .map(
                (r) => RoleModel(id: r.id, name: r.name, slug: r.slug).toJson())
            .toList(),
        'has_active_subscription': hasActiveSubscription,
        'subscription_status': subscriptionStatus,
        'created_at': createdAt?.toIso8601String(),
      };
}
