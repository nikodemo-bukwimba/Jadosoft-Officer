// shell_nav_items.dart
// ─────────────────────────────────────────────────────────────
// Jado Lite — Customer App navigation items.
//
// 5 fixed tabs — no permission gating needed for customer app.
// All tabs are always visible to authenticated customers.
//
// Order: Home → Shop → Orders → Messages → Profile
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../../customnav/nav_item.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../routes/app_router.dart';

abstract class ShellNavItems {
  static List<NavItem> buildNavItems({required AuthAuthenticated auth}) {
    return [
      // 1 — Home
      NavItem(
        id: 'home',
        label: 'Home',
        icon: Icons.home_outlined,
        path: AppRouter.home,
      ),

      // 2 — Shop (Products + Promotions accessible from here)
      NavItem(
        id: 'products',
        label: 'Shop',
        icon: Icons.medication_outlined,
        path: AppRouter.productList,
      ),

      // 3 — My Orders
      NavItem(
        id: 'orders',
        label: 'Orders',
        icon: Icons.shopping_bag_outlined,
        path: AppRouter.orderList,
      ),

      // 4 — Messages
      NavItem(
        id: 'conversations',
        label: 'Messages',
        icon: Icons.forum_outlined,
        path: AppRouter.conversationList,
      ),

      // 5 — Profile (always last)
      NavItem(
        id: 'profile',
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        path: AppRouter.profile,
      ),
    ];
  }
}