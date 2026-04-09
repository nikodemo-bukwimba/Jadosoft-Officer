// shell_nav_items.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Officer App navigation items.
//
// All features with existing pages exposed as direct nav items.
// visit, weekly_plan, daily_report deferred — no pages yet.
// Landing tab: productCatalogList (products)
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../../customnav/nav_item.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../routes/app_router.dart';

abstract class ShellNavItems {
  static List<NavItem> buildNavItems({required AuthAuthenticated auth}) {
    return [
      // 1 — Products
      NavItem(
        id: 'products',
        label: 'Products',
        icon: Icons.medication_outlined,
        path: AppRouter.productCatalogList,
      ),

      // 2 — Promotions
      NavItem(
        id: 'promotions',
        label: 'Promotions',
        icon: Icons.local_offer_outlined,
        path: AppRouter.promotionFeedList,
      ),

      // 3 — Customers
      NavItem(
        id: 'customers',
        label: 'Customers',
        icon: Icons.people_outline_rounded,
        path: AppRouter.customerList,
      ),

      // 4 — Messages
      NavItem(
        id: 'conversations',
        label: 'Messages',
        icon: Icons.forum_outlined,
        path: AppRouter.conversationList,
      ),

      // 5 — Notifications
      NavItem(
        id: 'notifications',
        label: 'Alerts',
        icon: Icons.notifications_outlined,
        path: AppRouter.notificationInboxList,
      ),

      // 6 — Dashboard
      NavItem(
        id: 'dashboard',
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        path: AppRouter.officerDashboard,
      ),

      // 7 — Profile
      NavItem(
        id: 'profile',
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        path: AppRouter.profile,
      ),

      // 8 — More (visits, weekly plans, daily reports — pages not yet generated)
      NavItem(
        id: 'home',
        label: 'More',
        icon: Icons.grid_view_outlined,
        path: AppRouter.home,
      ),
    ];
  }
}