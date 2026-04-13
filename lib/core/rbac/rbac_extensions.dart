// rbac_extensions.dart
import 'package:jadosoft_officer/features/auth/presentation/bloc/auth_state.dart';
// Officer app: change import package name to jadosoft_officer

extension RbacExtensions on AuthAuthenticated {
  // ══════════════════════════════════════════════════════════
  // GATING — permission checks (primary mechanism)
  // ══════════════════════════════════════════════════════════

  /// True if the active user has the given permission slug.
  /// Reads from the permissions list fetched from GET /auth/me at login.
  bool can(String permissionSlug) =>
      activeSession.permissions.any((p) => p.slug == permissionSlug);

  bool canAll(List<String> slugs) => slugs.every((slug) => can(slug));

  bool canAny(List<String> slugs) => slugs.any((slug) => can(slug));

  bool get canViewDashboard => can('dashboard.view');

  // ══════════════════════════════════════════════════════════
  // APP-TYPE ROUTING — role slug checks
  // Used ONLY by the router redirect to enforce app boundaries.
  // Never use these for UI show/hide — always use can() for that.
  // ══════════════════════════════════════════════════════════

  /// The primary role slug, lowercased. Empty string if no role assigned.
  String get _primarySlug =>
      activeSession.user.primaryRole?.slug.toLowerCase() ?? '';

  /// Allowed in ADMIN app — pure management roles only
  bool get isAdminAppRole =>
      _primarySlug == 'owner' ||
      _primarySlug.contains('super') ||
      _primarySlug.contains('support') ||
      _primarySlug.contains('auditor') ||
      _primarySlug.contains('ops');

  /// Allowed in OFFICER app — anyone who does field work
  /// Branch managers CAN use officer app — they supervise field officers
  bool get isOfficerAppRole =>
      _primarySlug.contains('officer') ||
      _primarySlug.contains('junior_officer') ||
      _primarySlug.contains('field') ||
      _primarySlug.contains(
        'branch',
      ) || // branch_manager → allowed in officer app
      _primarySlug.contains('pharma_rep') ||
      _primarySlug.contains('sales_rep');

  // ══════════════════════════════════════════════════════════
  // DISPLAY — role checks (badge, label, greeting ONLY)
  // ⚠ NEVER use these for show/hide or routing.
  // ══════════════════════════════════════════════════════════

  bool hasRole(String roleName) =>
      activeSession.user.roles.any((r) => r.name == roleName);

  bool hasAnyRole(List<String> names) => names.any((name) => hasRole(name));

  bool get isSuperAdmin => hasRole('super_admin');

  String get displayName => activeSession.user.displayName;

  String get primaryRoleName => activeSession.user.primaryRole?.name ?? 'User';

  int get permissionCount => activeSession.permissions.length;

  Set<String> get permissionSlugs =>
      activeSession.permissions.map((p) => p.slug).toSet();
}
