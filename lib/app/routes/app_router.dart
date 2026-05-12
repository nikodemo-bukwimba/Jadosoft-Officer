// app_router.dart
// -------------------------------------------------------------
// Jadosoft — Officer App Router
// -------------------------------------------------------------

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../config/di/injection_container.dart';
import '../../features/auth/domain/entities/account_session.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/account_picker_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/wrong_app_page.dart';
import '../../features/auth/presentation/pages/pending_activation_page.dart';
import '../../core/rbac/rbac_extensions.dart';
import '../../features/cart/cart_cubit.dart';
import '../../features/cart/cart_page.dart';
import '../../features/cart/checkout_page.dart';
import '../../features/order/presentation/bloc/order_bloc.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../shell/shell_page_home_tab.dart';
import '../shell/shell_nav_items.dart';
import '../../customnav/adaptive_nav_shell.dart';

// Conversations
import '../../features/conversation/presentation/bloc/conversation_bloc.dart';
import '../../features/conversation/presentation/bloc/conversation_event.dart';
import '../../features/conversation/presentation/pages/conversation_list_page.dart';
import '../../features/conversation/presentation/pages/conversation_detail_page.dart';
import '../../features/conversation/presentation/pages/conversation_form_page.dart';

// Customers
import '../../features/customer/presentation/bloc/customer_bloc.dart';
import '../../features/customer/presentation/bloc/customer_event.dart';
import '../../features/customer/presentation/pages/customer_list_page.dart';
import '../../features/customer/presentation/pages/customer_detail_page.dart';
import '../../features/customer/presentation/pages/customer_form_page.dart';

// Notification Inbox
import '../../features/notification_inbox/presentation/bloc/notification_inbox_bloc.dart';
import '../../features/notification_inbox/presentation/bloc/notification_inbox_event.dart';
import '../../features/notification_inbox/presentation/pages/notification_inbox_list_page.dart';
import '../../features/notification_inbox/presentation/pages/notification_inbox_detail_page.dart';

// Officer Dashboard
import '../../features/officer_dashboard/presentation/cubit/officer_dashboard_cubit.dart';
import '../../features/officer_dashboard/presentation/pages/officer_dashboard_dashboard_page.dart';

// Orders
import '../../features/order/presentation/bloc/order_event.dart';
import '../../features/order/presentation/pages/order_list_page.dart';
import '../../features/order/presentation/pages/order_detail_page.dart';
import '../../features/order/presentation/pages/order_form_page.dart';

// Payments
import '../../features/payment/presentation/bloc/payment_bloc.dart';
import '../../features/payment/presentation/bloc/payment_event.dart';
import '../../features/payment/presentation/pages/payment_list_page.dart';
import '../../features/payment/presentation/pages/payment_detail_page.dart';

// Weekly Plan
import '../../features/weekly_plan/presentation/bloc/weekly_plan_bloc.dart';
import '../../features/weekly_plan/presentation/bloc/weekly_plan_event.dart';
import '../../features/weekly_plan/presentation/pages/weekly_plan_list_page.dart';
import '../../features/weekly_plan/presentation/pages/weekly_plan_detail_page.dart';
import '../../features/weekly_plan/presentation/pages/weekly_plan_form_page.dart';
import '../../features/weekly_plan/presentation/enums/weekly_plan_form_node.dart';

// Daily Report
import '../../features/daily_report/presentation/bloc/daily_report_bloc.dart';
import '../../features/daily_report/presentation/bloc/daily_report_event.dart';
import '../../features/daily_report/presentation/pages/daily_report_list_page.dart';
import '../../features/daily_report/presentation/pages/daily_report_detail_page.dart';
import '../../features/daily_report/presentation/pages/daily_report_form_page.dart';
import '../../features/daily_report/presentation/enums/daily_report_form_node.dart';

// Visit
import '../../features/visit/presentation/bloc/visit_bloc.dart';
import '../../features/visit/presentation/bloc/visit_event.dart';
import '../../features/visit/presentation/pages/visit_list_page.dart';
import '../../features/visit/presentation/pages/visit_detail_page.dart';
import '../../features/visit/presentation/pages/visit_form_page.dart';
import '../../features/visit/presentation/enums/visit_form_node.dart';

// Products (read-only catalog)
import '../../features/product/presentation/bloc/product_bloc.dart';
import '../../features/product/presentation/bloc/product_event.dart';
import '../../features/product/presentation/pages/product_list_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';

// Promotions (read-only feed)
import '../../features/promotion/presentation/bloc/promotion_bloc.dart';
import '../../features/promotion/presentation/bloc/promotion_event.dart';
import '../../features/promotion/presentation/pages/promotion_list_page.dart';
import '../../features/promotion/presentation/pages/promotion_detail_page.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String accountPicker = '/account-picker';
  static const String wrongApp = '/wrong-app';
  static const String pendingActivation = '/pending-activation';
  static const String home = '/home';
  static const String profile = '/profile';

  // Products (read-only catalog for officers)
  static const String productCatalogList = '/products';
  static const String productCatalogDetail = '/products/:id';
  static String productDetailPath(String id) => '/products/$id';
  static String productCatalogDetailPath(String id) => '/products/$id';

  // Promotions (read-only feed for officers)
  static const String promotionFeedList = '/promotions';
  static const String promotionFeedDetail = '/promotions/:id';
  static String promotionDetailPath(String id) => '/promotions/$id';
  static String promotionFeedDetailPath(String id) => '/promotions/$id';

  // Cart & Checkout
  static const String cart = '/cart';
  static const String checkout = '/checkout';

  // Conversations
  static const String conversationList = '/conversations';
  static const String conversationDetail = '/conversations/:id';
  static const String conversationNew = '/conversations/new'; // ADD
  static String conversationNewPath = '/conversations/new';
  static String conversationDetailPath(String id) => '/conversations/$id';

  // Customers
  static const String customerList = '/customers';
  static const String customerDetail = '/customers/:id';
  static const String customerCreate = '/customers/new';
  static const String customerEdit = '/customers/:id/edit';
  static String customerDetailPath(String id) => '/customers/$id';
  static String customerEditPath(String id) => '/customers/$id/edit';

  // Notification Inbox
  static const String notificationInboxList = '/notifications';
  static const String notificationInboxDetail = '/notifications/:id';
  static String notificationInboxDetailPath(String id) => '/notifications/$id';
  static String notificationDetailPath(String id) => '/notifications/$id';

  // Officer Dashboard
  static const String officerDashboard = '/dashboard';

  // Orders
  static const String orderList = '/orders';
  static const String orderCreate = '/orders/new';
  static const String orderDetail = '/orders/:id';
  static String orderDetailPath(String id) => '/orders/$id';

  // Payments
  static const String paymentList = '/payments';
  static const String paymentDetail = '/payments/:id';
  static String paymentDetailPath(String id) => '/payments/$id';

  // Weekly Plan
  static const String weeklyPlanList = '/weekly-plans';
  static const String weeklyPlanCreate = '/weekly-plans/new';
  static const String weeklyPlanEdit = '/weekly-plans/:id/edit';
  static const String weeklyPlanDetail = '/weekly-plans/:id';
  static String weeklyPlanDetailPath(String id) => '/weekly-plans/$id';
  static String weeklyPlanEditPath(String id) => '/weekly-plans/$id/edit';

  // Visit
  static const String visitList = '/visits';
  static const String visitCreate = '/visits/new';
  static const String visitDetail = '/visits/:id';
  static String visitDetailPath(String id) => '/visits/$id';

  // Daily Report
  static const String dailyReportList = '/daily-reports';
  static const String dailyReportDetail = '/daily-reports/:id';
  static String dailyReportDetailPath(String id) => '/daily-reports/$id';
  static const String dailyReportCreate = '/daily-reports/new';

  static GoRouter createRouter(AuthBloc authBloc) {
    final notifier = AuthRouterNotifier(authBloc);

    return GoRouter(
      initialLocation: splash,
      refreshListenable: notifier,
      redirect: (context, state) =>
          _redirect(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(
            path: splash, builder: (context, state) => const _SplashScreen()),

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
        GoRoute(
          path: wrongApp,
          builder: (context, state) =>
              const WrongAppPage(officerInAdminApp: false),
        ),
        GoRoute(
          path: pendingActivation,
          builder: (context, state) => const PendingActivationPage(),
        ),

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
            return BlocProvider.value(
              value: sl<CartCubit>(),
              child: AdaptiveNavShell(
                router: GoRouter.of(context),
                items: ShellNavItems.buildNavItems(auth: authState),
                railFooter: _LogoutFooter(),
                child: child,
              ),
            );
          },
          routes: [
            GoRoute(path: home, builder: (context, state) => const HomeTab()),
            GoRoute(
                path: profile,
                builder: (context, state) => const ProfilePage()),

            // ── Cart ───────────────────────────────────────
            GoRoute(path: cart, builder: (context, state) => const CartPage()),

            // ── Checkout ───────────────────────────────────
            GoRoute(
              path: checkout,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<OrderBloc>(),
                child: const CheckoutPage(),
              ),
            ),

            // ── Products (read-only catalog) ───────────────
            // List MUST come before detail so GoRouter evaluates it first.
            GoRoute(
              path: productCatalogList,
              builder: (context, state) => BlocProvider(
                create: (_) =>
                    sl<ProductBloc>()..add(ProductLoadAllRequested()),
                child: const ProductListPage(),
              ),
            ),
            GoRoute(
              path: productCatalogDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<ProductBloc>()..add(ProductLoadOneRequested(id)),
                  child: const ProductDetailPage(),
                );
              },
            ),

            // ── Promotions (read-only feed) ────────────────
            GoRoute(
              path: promotionFeedList,
              builder: (context, state) => BlocProvider(
                create: (_) =>
                    sl<PromotionBloc>()..add(PromotionLoadAllRequested()),
                child: const PromotionListPage(),
              ),
            ),
            GoRoute(
              path: promotionFeedDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<PromotionBloc>()..add(PromotionLoadOneRequested(id)),
                  child: const PromotionDetailPage(),
                );
              },
            ),

// ── Conversations ───────────────────────────────────────────────
            GoRoute(
              path: conversationList,
              builder: (context, state) {
                return BlocProvider(
                  create: (_) => sl<ConversationBloc>()
                    ..add(ConversationLoadAllRequested()),
                  child: Builder(
                    builder: (ctx) {
                      // Read actorId from the already-created bloc (set at DI time)
                      // and pass it to the list page for displayName() calls.
                      final bloc = ctx.read<ConversationBloc>();
                      return ConversationListPage(
                        currentUserId: bloc.currentUserId,
                      );
                    },
                  ),
                );
              },
            ),

            GoRoute(
              path: conversationNew, // MUST be before conversationDetail
              builder: (_, s) {
                return MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => sl<ConversationBloc>()
                        ..add(ConversationLoadAllRequested()),
                    ),
                    // CustomerBloc provides the contact list for the form page.
                    BlocProvider(
                      create: (_) =>
                          sl<CustomerBloc>()..add(CustomerLoadAllRequested()),
                    ),
                  ],
                  child: const ConversationFormPage(
                    mode: ConversationFormMode.create,
                  ),
                );
              },
            ),

            GoRoute(
              path: conversationDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) => sl<ConversationBloc>()
                    ..add(ConversationLoadOneRequested(id)),
                  child: Builder(
                    builder: (ctx) {
                      final bloc = ctx.read<ConversationBloc>();
                      return ConversationDetailPage(
                        currentUserId: bloc.currentUserId,
                      );
                    },
                  ),
                );
              },
            ),
            // ── Customers ──────────────────────────────────
            GoRoute(
              path: customerList,
              builder: (context, state) => BlocProvider(
                create: (_) =>
                    sl<CustomerBloc>()..add(CustomerLoadAllRequested()),
                child: const CustomerListPage(),
              ),
            ),
            GoRoute(
              path: customerCreate,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<CustomerBloc>(),
                child: const CustomerFormPage(),
              ),
            ),
            GoRoute(
              path: '/customers/:id/edit',
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<CustomerBloc>()..add(CustomerLoadOneRequested(id)),
                  child: CustomerFormPage(mode: CustomerFormMode.edit, id: id),
                );
              },
            ),
            GoRoute(
              path: customerDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<CustomerBloc>()..add(CustomerLoadOneRequested(id)),
                  child: const CustomerDetailPage(),
                );
              },
            ),

            // ── Notification Inbox ─────────────────────────
            GoRoute(
              path: notificationInboxList,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<NotificationInboxBloc>()
                  ..add(NotificationInboxLoadAllRequested()),
                child: const NotificationInboxListPage(),
              ),
            ),
            GoRoute(
              path: notificationInboxDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) => sl<NotificationInboxBloc>()
                    ..add(NotificationInboxLoadOneRequested(id)),
                  child: const NotificationInboxDetailPage(),
                );
              },
            ),

            // ── Officer Dashboard ──────────────────────────
            GoRoute(
              path: officerDashboard,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<OfficerDashboardCubit>(),
                child: const OfficerDashboardDashboardPage(),
              ),
            ),

            // ── Orders ─────────────────────────────────────────
            GoRoute(
              path: orderCreate,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<OrderBloc>(),
                child: const OrderFormPage(),
              ),
            ),
            GoRoute(
              path: orderList,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<OrderBloc>()..add(OrderLoadAllRequested()),
                child: const OrderListPage(),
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

            // ── Payments ───────────────────────────────────
            GoRoute(
              path: paymentList,
              builder: (context, state) => BlocProvider(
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

            // ── Weekly Plan ────────────────────────────────
            GoRoute(
              path: weeklyPlanList,
              builder: (context, state) => BlocProvider(
                create: (_) =>
                    sl<WeeklyPlanBloc>()..add(WeeklyPlanLoadAllRequested()),
                child: const WeeklyPlanListPage(),
              ),
            ),
            GoRoute(
              path: weeklyPlanCreate,
              builder: (context, state) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<WeeklyPlanBloc>()),
                  BlocProvider(
                    create: (_) =>
                        sl<CustomerBloc>()..add(CustomerLoadAllRequested()),
                  ),
                ],
                child: const WeeklyPlanFormPage(
                  mode: WeeklyPlanFormNode.create,
                ),
              ),
            ),
            GoRoute(
              path: weeklyPlanEdit,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => sl<WeeklyPlanBloc>()
                        ..add(WeeklyPlanLoadOneRequested(id)),
                    ),
                    BlocProvider(
                      create: (_) =>
                          sl<CustomerBloc>()..add(CustomerLoadAllRequested()),
                    ),
                  ],
                  child: WeeklyPlanFormPage(
                    mode: WeeklyPlanFormNode.edit,
                    id: id,
                  ),
                );
              },
            ),
            GoRoute(
              path: weeklyPlanDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<WeeklyPlanBloc>()..add(WeeklyPlanLoadOneRequested(id)),
                  child: const WeeklyPlanDetailPage(),
                );
              },
              routes: [
                GoRoute(
                  path: 'edit', // resolves to '/weekly-plans/:id/edit'
                  builder: (_, s) {
                    final id = s.pathParameters['id'] ?? '';
                    return BlocProvider(
                      create: (_) => sl<WeeklyPlanBloc>()
                        ..add(WeeklyPlanLoadOneRequested(id)),
                      child: WeeklyPlanFormPage(
                        mode: WeeklyPlanFormNode.edit,
                        id: id,
                      ),
                    );
                  },
                ),
              ],
            ),

            // ── Daily Report ───────────────────────────────
            GoRoute(
              path: dailyReportList,
              builder: (context, state) => BlocProvider(
                create: (_) =>
                    sl<DailyReportBloc>()..add(DailyReportLoadAllRequested()),
                child: const DailyReportListPage(),
              ),
            ),
            GoRoute(
              path: dailyReportCreate,
              builder: (context, state) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<DailyReportBloc>()),
                  BlocProvider(create: (_) => sl<VisitBloc>()),
                ],
                child: const DailyReportFormPage(
                  mode: DailyReportFormNode.create,
                ),
              ),
            ),
            GoRoute(
              path: dailyReportDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) => sl<DailyReportBloc>()
                    ..add(DailyReportLoadOneRequested(id)),
                  child: const DailyReportDetailPage(),
                );
              },
            ),

            // ── Visit ──────────────────────────────────────
            // IMPORTANT: visitCreate ('/visits/new') MUST come before
            // visitDetail ('/visits/:id') so GoRouter matches 'new'
            // as a literal path, not as an :id parameter.
            GoRoute(
              path: visitList,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<VisitBloc>()..add(VisitLoadAllRequested()),
                child: const VisitListPage(),
              ),
            ),
            GoRoute(
              path: visitCreate,
              builder: (context, state) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<VisitBloc>()),
                  BlocProvider(
                    create: (_) =>
                        sl<CustomerBloc>()..add(CustomerLoadAllRequested()),
                  ),
                ],
                child: const VisitFormPage(mode: VisitFormNode.create),
              ),
            ),
            GoRoute(
              path: visitDetail,
              builder: (_, s) {
                final id = s.pathParameters['id'] ?? '';
                return BlocProvider(
                  create: (_) =>
                      sl<VisitBloc>()..add(VisitLoadOneRequested(id)),
                  child: VisitDetailPage(visitId: id),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Route "${state.uri}" not found'))),
    );
  }

  static String? _redirect(AuthState authState, String location) {
    const authRoutes = {login, register, accountPicker, wrongApp};
    final isAuthRoute = authRoutes.contains(location);
    final isShellRoute = !isAuthRoute && location != splash;

    if (authState is AuthAuthenticated) {
      final hasNoRole =
          !authState.isAdminAppRole && !authState.isOfficerAppRole;

      // Only block pure platform admins (owner, super_admin etc)
      // Branch managers are allowed — they do field work too
      final isPureAdminInOfficerApp =
          authState.isAdminAppRole && !authState.isOfficerAppRole;

      if (isShellRoute && hasNoRole && location != pendingActivation) {
        return pendingActivation;
      }
      if (isShellRoute && isPureAdminInOfficerApp) return wrongApp;

      if ((location == pendingActivation || location == wrongApp) &&
          !hasNoRole &&
          !isPureAdminInOfficerApp) {
        return home;
      }

      if (location == splash) return home;
      return null;
    }

    final isAuthRoute2 = {login, register, accountPicker}.contains(location);
    return switch (authState) {
      AuthInitial() => location == splash ? null : splash,
      AuthLoading() => isShellRoute ? splash : null,
      AuthAccountsUpdated() => location == splash ? home : null,
      AuthNeedsAccountPicker() => isAuthRoute2 ? null : accountPicker,
      AuthUnauthenticated() =>
        isShellRoute || location == splash ? login : null,
      AuthSwitching() => null,
      AuthFailureState() => isShellRoute ? login : null,
      _ => isShellRoute ? login : null,
    };
  }
}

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
              'Jadosoft Officer',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(color: scheme.primary, strokeWidth: 2.5),
          ],
        ),
      ),
    );
  }
}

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
            onTap: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }
}
