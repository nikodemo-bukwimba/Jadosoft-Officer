// app_router.dart
// -------------------------------------------------------------
// Application routing — GoRouter configuration.
// Jado Lite — Customer App
// Features: auth, profile, products, promotions, orders,
//           payments, notifications, conversations
// -------------------------------------------------------------

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../config/di/injection_container.dart';
import '../../core/enums/form_mode.dart';
import '../../features/auth/domain/entities/account_session.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/account_picker_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../shell/shell_page_home_tab.dart';
import '../shell/shell_nav_items.dart';
import '../../customnav/adaptive_nav_shell.dart';

// Products
import '../../features/product/presentation/bloc/product_bloc.dart';
import '../../features/product/presentation/bloc/product_event.dart';
import '../../features/product/presentation/pages/product_list_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';

// Promotions
import '../../features/promotion/presentation/bloc/promotion_bloc.dart';
import '../../features/promotion/presentation/bloc/promotion_event.dart';
import '../../features/promotion/presentation/pages/promotion_list_page.dart';
import '../../features/promotion/presentation/pages/promotion_detail_page.dart';

// Conversations
import '../../features/conversation/presentation/bloc/conversation_bloc.dart';
import '../../features/conversation/presentation/bloc/conversation_event.dart';
import '../../features/conversation/presentation/pages/conversation_list_page.dart';
import '../../features/conversation/presentation/pages/conversation_detail_page.dart';
import '../../features/conversation/presentation/pages/conversation_form_page.dart'
    show ConversationFormMode;

// Orders
import '../../features/order/presentation/bloc/order_bloc.dart';
import '../../features/order/presentation/bloc/order_event.dart';
import '../../features/order/presentation/pages/order_list_page.dart';
import '../../features/order/presentation/pages/order_detail_page.dart';
import '../../features/order/presentation/pages/order_form_page.dart';
import '../../features/order/presentation/enums/order_form_node.dart';

// Payments
import '../../features/payment/presentation/bloc/payment_bloc.dart';
import '../../features/payment/presentation/bloc/payment_event.dart';
import '../../features/payment/presentation/pages/payment_list_page.dart';
import '../../features/payment/presentation/pages/payment_detail_page.dart';

// Notifications
import '../../features/notification/presentation/bloc/notification_bloc.dart';
import '../../features/notification/presentation/bloc/notification_event.dart';
import '../../features/notification/presentation/pages/notification_list_page.dart';
import '../../features/notification/presentation/pages/notification_detail_page.dart';

class AppRouter {
  // ── Core routes ────────────────────────────────────────────
  static const String splash        = '/';
  static const String login         = '/login';
  static const String register      = '/register';
  static const String accountPicker = '/account-picker';
  static const String home          = '/home';
  static const String profile       = '/profile';

  // ── Products ───────────────────────────────────────────────
  static const String productList   = '/products';
  static const String productDetail = '/products/:id';
  static String productDetailPath(String id) => '/products/$id';

  // ── Promotions ─────────────────────────────────────────────
  static const String promotionList   = '/promotions';
  static const String promotionDetail = '/promotions/:id';
  static String promotionDetailPath(String id) => '/promotions/$id';

  // ── Conversations ──────────────────────────────────────────
  static const String conversationList   = '/conversations';
  static const String conversationDetail = '/conversations/:id';
  static String conversationDetailPath(String id) => '/conversations/$id';

  // ── Orders ─────────────────────────────────────────────────
  static const String orderList   = '/orders';
  static const String orderCreate = '/orders/create';
  static const String orderDetail = '/orders/:id';
  static String orderDetailPath(String id) => '/orders/$id';

  // ── Payments ───────────────────────────────────────────────
  static const String paymentList   = '/payments';
  static const String paymentDetail = '/payments/:id';
  static String paymentDetailPath(String id) => '/payments/$id';

  // ── Notifications ──────────────────────────────────────────
  static const String notificationList   = '/notifications';
  static const String notificationDetail = '/notifications/:id';
  static String notificationDetailPath(String id) => '/notifications/$id';

  // ── Router factory ─────────────────────────────────────────
  static GoRouter createRouter(AuthBloc authBloc) {
    final notifier = AuthRouterNotifier(authBloc);

    return GoRouter(
      initialLocation: splash,
      refreshListenable: notifier,
      redirect: (context, state) =>
          _redirect(authBloc.state, state.matchedLocation),
      routes: [
        // ── Splash ──────────────────────────────────────────
        GoRoute(path: splash, builder: (_, _) => const _SplashScreen()),

        // ── Login ───────────────────────────────────────────
        GoRoute(
          path: login,
          builder: (_, routeState) {
            final args = routeState.extra as Map<String, dynamic>?;
            return BlocProvider.value(
              value: authBloc,
              child: LoginPage(
                addAccount: args?['addAccount'] as bool? ?? false,
              ),
            );
          },
        ),

        // ── Register ────────────────────────────────────────
        GoRoute(
          path: register,
          builder: (_, routeState) {
            final args = routeState.extra as Map<String, dynamic>?;
            return BlocProvider.value(
              value: authBloc,
              child: RegisterPage(
                addAccount: args?['addAccount'] as bool? ?? false,
              ),
            );
          },
        ),

        // ── Account picker ──────────────────────────────────
        GoRoute(
          path: accountPicker,
          builder: (_, routeState) {
            final args = routeState.extra as Map<String, dynamic>?;
            final mode = args?['mode'] == 'add'
                ? AccountPickerMode.add
                : AccountPickerMode.picker;
            final authState = authBloc.state;
            List<AccountSession> initialAccounts = [];
            String? initialActiveEmail;
            if (authState is AuthAuthenticated) {
              initialAccounts = authState.savedAccounts;
              initialActiveEmail = authState.activeSession.user.email;
            } else if (authState is AuthNeedsAccountPicker) {
              initialAccounts = authState.savedAccounts;
            } else if (authState is AuthAccountsUpdated) {
              initialAccounts = authState.savedAccounts;
              initialActiveEmail = authState.activeSession.user.email;
            }
            return BlocProvider.value(
              value: authBloc,
              child: AccountPickerPage(
                mode: mode,
                initialAccounts: initialAccounts,
                initialActiveEmail: initialActiveEmail,
              ),
            );
          },
        ),

        // ── Authenticated shell ─────────────────────────────
        ShellRoute(
          builder: (context, state, child) {
            final authState = context.read<AuthBloc>().state;
            if (authState is! AuthAuthenticated) return child;
            return AdaptiveNavShell(
              router: GoRouter.of(context),
              items: ShellNavItems.buildNavItems(auth: authState),
              railFooter: _LogoutFooter(),
              child: child,
            );
          },
          routes: [
            // Home
            GoRoute(path: home, builder: (_, _) => const HomeTab()),

            // Profile
            GoRoute(path: profile, builder: (_, _) => const ProfilePage()),

            // ── Products ─────────────────────────────────────
            GoRoute(
              path: productList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<ProductBloc>()..add(ProductLoadAllRequested()),
                child: const ProductListPage(),
              ),
            ),
            GoRoute(
              path: productDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<ProductBloc>()..add(ProductLoadOneRequested(id)),
                  child: const ProductDetailPage(),
                );
              },
            ),

            // ── Promotions ───────────────────────────────────
            GoRoute(
              path: promotionList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<PromotionBloc>()..add(PromotionLoadAllRequested()),
                child: const PromotionListPage(),
              ),
            ),
            GoRoute(
              path: promotionDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<PromotionBloc>()..add(PromotionLoadOneRequested(id)),
                  child: const PromotionDetailPage(),
                );
              },
            ),

            // ── Conversations ────────────────────────────────
            GoRoute(
              path: conversationList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<ConversationBloc>()
                      ..add(ConversationLoadAllRequested()),
                child: const ConversationListPage(),
              ),
            ),
            GoRoute(
              path: conversationDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<ConversationBloc>()
                        ..add(ConversationLoadOneRequested(id)),
                  child: const ConversationDetailPage(),
                );
              },
            ),

            // ── Orders ───────────────────────────────────────
            GoRoute(
              path: orderList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<OrderBloc>()..add(OrderLoadAllRequested()),
                child: const OrderListPage(),
              ),
            ),
            GoRoute(
              path: orderCreate,
              builder: (_, _) => BlocProvider(
                create: (_) => sl<OrderBloc>(),
                child: const OrderFormPage(mode: OrderFormNode.create),
              ),
            ),
            GoRoute(
              path: orderDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<OrderBloc>()..add(OrderLoadOneRequested(id)),
                  child: const OrderDetailPage(),
                );
              },
            ),

            // ── Payments ─────────────────────────────────────
            GoRoute(
              path: paymentList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<PaymentBloc>()..add(PaymentLoadAllRequested()),
                child: const PaymentListPage(),
              ),
            ),
            GoRoute(
              path: paymentDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<PaymentBloc>()..add(PaymentLoadOneRequested(id)),
                  child: const PaymentDetailPage(),
                );
              },
            ),

            // ── Notifications ────────────────────────────────
            GoRoute(
              path: notificationList,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    sl<NotificationBloc>()
                      ..add(NotificationLoadAllRequested()),
                child: const NotificationListPage(),
              ),
            ),
            GoRoute(
              path: notificationDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<NotificationBloc>()
                        ..add(NotificationLoadOneRequested(id)),
                  child: const NotificationDetailPage(),
                );
              },
            ),
          ],
        ),
      ],

      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Route "${state.uri}" not found')),
      ),
    );
  }

  // ── Redirect logic ─────────────────────────────────────────
  static const _authRoutes = {login, register, accountPicker};

  static String? _redirect(AuthState authState, String location) {
    final isAuthRoute = _authRoutes.contains(location);
    final isShellRoute = !isAuthRoute && location != splash;

    return switch (authState) {
      AuthInitial()            => location == splash ? null : splash,
      AuthLoading()            => isShellRoute ? splash : null,
      AuthAuthenticated()      => location == splash ? home : null,
      AuthAccountsUpdated()    => location == splash ? home : null,
      AuthNeedsAccountPicker() => isAuthRoute ? null : accountPicker,
      AuthUnauthenticated()    => isShellRoute || location == splash ? login : null,
      AuthSwitching()          => null,
      AuthFailureState()       => isShellRoute ? login : null,
      _                        => isShellRoute ? login : null,
    };
  }
}

// ── AuthRouterNotifier ──────────────────────────────────────
class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ── Splash screen ───────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.local_pharmacy_outlined,
                size: 36,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Jado Lite',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(
                color: scheme.primary, strokeWidth: 2.5),
          ],
        ),
      ),
    );
  }
}

// ── Logout footer ───────────────────────────────────────────
class _LogoutFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated
            ? state.activeSession.user.displayName
            : '';
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: ListTile(
            leading: Icon(Icons.logout, color: scheme.error),
            title: Text(
              'Sign Out',
              style: TextStyle(
                color: scheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: user.isNotEmpty
                ? Text(
                    user,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            onTap: () =>
                context.read<AuthBloc>().add(AuthLogoutRequested()),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }
}