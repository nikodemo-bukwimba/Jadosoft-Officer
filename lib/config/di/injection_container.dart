// injection_container.dart
// -------------------------------------------------------------
// Dependency injection setup using get_it.
// Jado Lite — Customer App
// -------------------------------------------------------------

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/database/profile_cache_dao.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/token_refresh_config.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/context/org_context.dart';

// Auth
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/switch_account_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Profile
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';

// Mobile Money (L5)
import 'package:jadosoft_officer/features/mobile_money/data/client/mobile_money_client.dart';
import 'package:jadosoft_officer/features/mobile_money/data/client/mobile_money_mock_client.dart';
import 'package:jadosoft_officer/features/mobile_money/domain/services/mobile_money_service.dart';
import 'package:jadosoft_officer/features/mobile_money/presentation/cubit/mobile_money_cubit.dart';

// Products (L2)
import 'package:jadosoft_officer/features/product/data/datasources/product_remote_datasource.dart';
import 'package:jadosoft_officer/features/product/data/repositories/product_repository_impl.dart';
import 'package:jadosoft_officer/features/product/domain/repositories/product_repository.dart';
import 'package:jadosoft_officer/features/product/domain/usecases/get_all_product_usecase.dart';
import 'package:jadosoft_officer/features/product/domain/usecases/get_product_usecase.dart';
import 'package:jadosoft_officer/features/product/domain/usecases/create_product_usecase.dart';
import 'package:jadosoft_officer/features/product/domain/usecases/update_product_usecase.dart';
import 'package:jadosoft_officer/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:jadosoft_officer/features/product/domain/services/product_domain_service.dart';
import 'package:jadosoft_officer/features/product/domain/guards/product_transition_guard.dart';
import 'package:jadosoft_officer/features/product/presentation/bloc/product_bloc.dart';

// Promotions (L3)
import 'package:jadosoft_officer/features/promotion/data/datasources/promotion_remote_datasource.dart';
import 'package:jadosoft_officer/features/promotion/data/datasources/promotion_mock_datasource.dart';
import 'package:jadosoft_officer/features/promotion/data/repositories/promotion_repository_impl.dart';
import 'package:jadosoft_officer/features/promotion/domain/repositories/promotion_repository.dart';
import 'package:jadosoft_officer/features/promotion/domain/usecases/get_all_promotion_usecase.dart';
import 'package:jadosoft_officer/features/promotion/domain/usecases/get_promotion_usecase.dart';
import 'package:jadosoft_officer/features/promotion/domain/usecases/create_promotion_usecase.dart';
import 'package:jadosoft_officer/features/promotion/domain/usecases/update_promotion_usecase.dart';
import 'package:jadosoft_officer/features/promotion/domain/usecases/delete_promotion_usecase.dart';
import 'package:jadosoft_officer/features/promotion/domain/services/promotion_domain_service.dart';
import 'package:jadosoft_officer/features/promotion/domain/guards/promotion_transition_guard.dart';
import 'package:jadosoft_officer/features/promotion/presentation/bloc/promotion_bloc.dart';

// Conversations (L1)
import 'package:jadosoft_officer/features/conversation/data/datasources/conversation_remote_datasource.dart';
import 'package:jadosoft_officer/features/conversation/data/datasources/conversation_mock_datasource.dart';
import 'package:jadosoft_officer/features/conversation/data/repositories/conversation_repository_impl.dart';
import 'package:jadosoft_officer/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:jadosoft_officer/features/conversation/domain/usecases/get_all_conversation_usecase.dart';
import 'package:jadosoft_officer/features/conversation/domain/usecases/get_conversation_usecase.dart';
import 'package:jadosoft_officer/features/conversation/domain/usecases/create_conversation_usecase.dart';
import 'package:jadosoft_officer/features/conversation/domain/usecases/update_conversation_usecase.dart';
import 'package:jadosoft_officer/features/conversation/domain/usecases/delete_conversation_usecase.dart';
import 'package:jadosoft_officer/features/conversation/presentation/bloc/conversation_bloc.dart';

// Orders (L3)
import 'package:jadosoft_officer/features/order/data/datasources/order_remote_datasource.dart';
import 'package:jadosoft_officer/features/order/data/repositories/order_repository_impl.dart';
import 'package:jadosoft_officer/features/order/domain/repositories/order_repository.dart';
import 'package:jadosoft_officer/features/order/domain/usecases/get_all_order_usecase.dart';
import 'package:jadosoft_officer/features/order/domain/usecases/get_order_usecase.dart';
import 'package:jadosoft_officer/features/order/domain/usecases/create_order_usecase.dart';
import 'package:jadosoft_officer/features/order/domain/services/order_domain_service.dart';
import 'package:jadosoft_officer/features/order/presentation/bloc/order_bloc.dart';

// Payments (L1)
import 'package:jadosoft_officer/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:jadosoft_officer/features/payment/data/datasources/payment_mock_datasource.dart';
import 'package:jadosoft_officer/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:jadosoft_officer/features/payment/domain/repositories/payment_repository.dart';
import 'package:jadosoft_officer/features/payment/domain/usecases/get_all_payment_usecase.dart';
import 'package:jadosoft_officer/features/payment/domain/usecases/get_payment_usecase.dart';
import 'package:jadosoft_officer/features/payment/domain/usecases/create_payment_usecase.dart';
import 'package:jadosoft_officer/features/payment/domain/usecases/update_payment_usecase.dart';
import 'package:jadosoft_officer/features/payment/domain/usecases/delete_payment_usecase.dart';
import 'package:jadosoft_officer/features/payment/presentation/bloc/payment_bloc.dart';

// Notifications (L2)
import 'package:jadosoft_officer/features/notification/data/datasources/notification_remote_datasource.dart';
import 'package:jadosoft_officer/features/notification/data/datasources/notification_mock_datasource.dart';
import 'package:jadosoft_officer/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:jadosoft_officer/features/notification/domain/repositories/notification_repository.dart';
import 'package:jadosoft_officer/features/notification/domain/usecases/get_all_notification_usecase.dart';
import 'package:jadosoft_officer/features/notification/domain/usecases/get_notification_usecase.dart';
import 'package:jadosoft_officer/features/notification/domain/usecases/create_notification_usecase.dart';
import 'package:jadosoft_officer/features/notification/domain/usecases/update_notification_usecase.dart';
import 'package:jadosoft_officer/features/notification/domain/usecases/delete_notification_usecase.dart';
import 'package:jadosoft_officer/features/notification/domain/services/notification_domain_service.dart';
import 'package:jadosoft_officer/features/notification/domain/guards/notification_transition_guard.dart';
import 'package:jadosoft_officer/features/notification/presentation/bloc/notification_bloc.dart';

// Add these imports at the top of injection_container.dart

// Product Catalog (L1)
import 'package:jadosoft_officer/features/product_catalog/data/datasources/product_catalog_remote_datasource.dart';
import 'package:jadosoft_officer/features/product_catalog/data/repositories/product_catalog_repository_impl.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/repositories/product_catalog_repository.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/usecases/get_all_product_catalog_usecase.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/usecases/get_product_catalog_usecase.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/usecases/create_product_catalog_usecase.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/usecases/update_product_catalog_usecase.dart';
import 'package:jadosoft_officer/features/product_catalog/domain/usecases/delete_product_catalog_usecase.dart';
import 'package:jadosoft_officer/features/product_catalog/presentation/bloc/product_catalog_bloc.dart';

// Promotion Feed (L1)
import 'package:jadosoft_officer/features/promotion_feed/data/datasources/promotion_feed_remote_datasource.dart';
import 'package:jadosoft_officer/features/promotion_feed/data/repositories/promotion_feed_repository_impl.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/repositories/promotion_feed_repository.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/usecases/get_all_promotion_feed_usecase.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/usecases/get_promotion_feed_usecase.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/usecases/create_promotion_feed_usecase.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/usecases/update_promotion_feed_usecase.dart';
import 'package:jadosoft_officer/features/promotion_feed/domain/usecases/delete_promotion_feed_usecase.dart';
import 'package:jadosoft_officer/features/promotion_feed/presentation/bloc/promotion_feed_bloc.dart';

// Customer (L1)
import 'package:jadosoft_officer/features/customer/data/datasources/customer_remote_datasource.dart';
import 'package:jadosoft_officer/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:jadosoft_officer/features/customer/domain/repositories/customer_repository.dart';
import 'package:jadosoft_officer/features/customer/domain/usecases/get_all_customer_usecase.dart';
import 'package:jadosoft_officer/features/customer/domain/usecases/get_customer_usecase.dart';
import 'package:jadosoft_officer/features/customer/domain/usecases/create_customer_usecase.dart';
import 'package:jadosoft_officer/features/customer/domain/usecases/update_customer_usecase.dart';
import 'package:jadosoft_officer/features/customer/domain/usecases/delete_customer_usecase.dart';
import 'package:jadosoft_officer/features/customer/presentation/bloc/customer_bloc.dart';

// Notification Inbox (L1)
import 'package:jadosoft_officer/features/notification_inbox/data/datasources/notification_inbox_remote_datasource.dart';
import 'package:jadosoft_officer/features/notification_inbox/data/repositories/notification_inbox_repository_impl.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/repositories/notification_inbox_repository.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/usecases/get_all_notification_inbox_usecase.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/usecases/get_notification_inbox_usecase.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/usecases/create_notification_inbox_usecase.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/usecases/update_notification_inbox_usecase.dart';
import 'package:jadosoft_officer/features/notification_inbox/domain/usecases/delete_notification_inbox_usecase.dart';
import 'package:jadosoft_officer/features/notification_inbox/presentation/bloc/notification_inbox_bloc.dart';

// Officer Dashboard
import 'package:jadosoft_officer/features/officer_dashboard/data/providers/visit_data_provider_impl.dart';
import 'package:jadosoft_officer/features/officer_dashboard/data/providers/weekly_plan_data_provider_impl.dart';
import 'package:jadosoft_officer/features/officer_dashboard/data/providers/daily_report_data_provider_impl.dart';
import 'package:jadosoft_officer/features/officer_dashboard/data/providers/customer_data_provider_impl.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/providers/visit_data_provider.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/providers/weekly_plan_data_provider.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/providers/daily_report_data_provider.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/providers/customer_data_provider.dart';
import 'package:jadosoft_officer/features/officer_dashboard/domain/usecases/get_officer_dashboard_usecase.dart';
import 'package:jadosoft_officer/features/officer_dashboard/presentation/cubit/officer_dashboard_cubit.dart';

// Visit (domain only — no bloc yet)
import 'package:jadosoft_officer/features/visit/data/datasources/visit_remote_datasource.dart';
import 'package:jadosoft_officer/features/visit/data/repositories/visit_repository_impl.dart';
import 'package:jadosoft_officer/features/visit/domain/repositories/visit_repository.dart';
import 'package:jadosoft_officer/features/visit/domain/usecases/get_all_visit_usecase.dart';
import 'package:jadosoft_officer/features/visit/domain/usecases/get_visit_usecase.dart';
import 'package:jadosoft_officer/features/visit/domain/usecases/create_visit_usecase.dart';
import 'package:jadosoft_officer/features/visit/domain/usecases/update_visit_usecase.dart';

import 'package:jadosoft_officer/features/visit/domain/guards/visit_transition_guard.dart';
import 'package:jadosoft_officer/features/visit/domain/services/visit_domain_service.dart';
import 'package:jadosoft_officer/features/visit/data/datasources/visit_pharma_datasource.dart';
import 'package:jadosoft_officer/features/visit/presentation/bloc/visit_bloc.dart';

// Weekly Plan (domain only — no bloc yet)
import 'package:jadosoft_officer/features/weekly_plan/data/datasources/weekly_plan_remote_datasource.dart';
import 'package:jadosoft_officer/features/weekly_plan/data/repositories/weekly_plan_repository_impl.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/repositories/weekly_plan_repository.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/usecases/get_all_weekly_plan_usecase.dart';

// Daily Report (domain only — no bloc yet)
import 'package:jadosoft_officer/features/daily_report/data/datasources/daily_report_remote_datasource.dart';
import 'package:jadosoft_officer/features/daily_report/data/datasources/daily_report_mock_datasource.dart';
import 'package:jadosoft_officer/features/daily_report/data/repositories/daily_report_repository_impl.dart';
import 'package:jadosoft_officer/features/daily_report/domain/repositories/daily_report_repository.dart';
import 'package:jadosoft_officer/features/daily_report/domain/usecases/get_all_daily_report_usecase.dart';

// Daily Report — full BLoC (was domain-only)
import 'package:jadosoft_officer/features/daily_report/domain/usecases/get_daily_report_usecase.dart';
import 'package:jadosoft_officer/features/daily_report/domain/usecases/create_daily_report_usecase.dart';
import 'package:jadosoft_officer/features/daily_report/domain/usecases/update_daily_report_usecase.dart';
import 'package:jadosoft_officer/features/daily_report/domain/usecases/delete_daily_report_usecase.dart';
import 'package:jadosoft_officer/features/daily_report/domain/guards/daily_report_transition_guard.dart';
import 'package:jadosoft_officer/features/daily_report/domain/services/daily_report_domain_service.dart';
import 'package:jadosoft_officer/features/daily_report/presentation/bloc/daily_report_bloc.dart';

// Weekly Plan — full BLoC (officer-scoped)
import 'package:jadosoft_officer/features/weekly_plan/domain/usecases/get_weekly_plan_usecase.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/usecases/create_weekly_plan_usecase.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/usecases/update_weekly_plan_usecase.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/usecases/delete_weekly_plan_usecase.dart';
import 'package:jadosoft_officer/features/weekly_plan/domain/services/weekly_plan_domain_service.dart';
import 'package:jadosoft_officer/features/weekly_plan/presentation/bloc/weekly_plan_bloc.dart';
import 'package:jadosoft_officer/features/weekly_plan/data/datasources/weekly_plan_mock_datasource.dart';

// Cart
import 'package:jadosoft_officer/features/cart/cart_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── 1. Infrastructure ──────────────────────────────────────
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl<FlutterSecureStorage>()),
  );
  sl.registerLazySingleton<OrgContext>(
    () => OrgContext(storage: sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<TokenRefreshConfig>(
    () => const TokenRefreshConfig.disabled(),
  );
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(
      sl<SecureStorageService>(),
      refreshConfig: sl<TokenRefreshConfig>(),
    ),
  );
  sl.registerLazySingleton<Dio>(
    () => buildSecureDioClient(authInterceptor: sl<AuthInterceptor>()),
  );

  // ── 2. Local database (Drift) ──────────────────────────────
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<ProfileCacheDao>(
    () => sl<AppDatabase>().profileCacheDao,
  );

  // ── 3. Auth ────────────────────────────────────────────────
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDataSource>(),
      local: sl<AuthLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RegisterUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutAccountUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SwitchAccountUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetActiveSessionUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetSavedAccountsUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RefreshSessionUseCase(sl<AuthRepository>()));
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      login: sl<LoginUseCase>(),
      register: sl<RegisterUseCase>(),
      logout: sl<LogoutUseCase>(),
      logoutAccount: sl<LogoutAccountUseCase>(),
      switchAccount: sl<SwitchAccountUseCase>(),
      getActiveSession: sl<GetActiveSessionUseCase>(),
      getSavedAccounts: sl<GetSavedAccountsUseCase>(),
      refreshSession: sl<RefreshSessionUseCase>(),
    ),
  );

  // ── 4. Profile ─────────────────────────────────────────────
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remote: sl<ProfileRemoteDataSource>()),
  );
  sl.registerLazySingleton(() => GetProfileUseCase(sl<ProfileRepository>()));
  sl.registerFactory<ProfileBloc>(() => ProfileBloc(sl<GetProfileUseCase>()));

  // ── 5. Mobile Money (L5) ───────────────────────────────────
  sl.registerLazySingleton<MobileMoneyClient>(() => MobileMoneyMockClient());
  sl.registerLazySingleton(() => MobileMoneyService(client: sl()));
  sl.registerFactory<MobileMoneyCubit>(() => MobileMoneyCubit(service: sl()));

  // ── 6. Cart ────────────────────────────────────────────────
  // Singleton so cart persists across pages during session.
  sl.registerLazySingleton<CartCubit>(() => CartCubit());

  // ── 7. Products (L2) ───────────────────────────────────────
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => ProductTransitionGuard());
  sl.registerLazySingleton(
    () => ProductDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllProductUseCase(sl()));
  sl.registerLazySingleton(() => GetProductUseCase(sl()));
  sl.registerLazySingleton(() => CreateProductUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProductUseCase(sl()));
  sl.registerLazySingleton(() => DeleteProductUseCase(sl()));
  sl.registerFactory<ProductBloc>(
    () => ProductBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 8. Promotions (L3) ─────────────────────────────────────
  sl.registerLazySingleton<PromotionRemoteDataSource>(
    () => PromotionMockDataSource(),
  );
  sl.registerLazySingleton<PromotionRepository>(
    () => PromotionRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => PromotionTransitionGuard());
  sl.registerLazySingleton(
    () => PromotionDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllPromotionUseCase(sl()));
  sl.registerLazySingleton(() => GetPromotionUseCase(sl()));
  sl.registerLazySingleton(() => CreatePromotionUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePromotionUseCase(sl()));
  sl.registerLazySingleton(() => DeletePromotionUseCase(sl()));
  sl.registerFactory<PromotionBloc>(
    () => PromotionBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 9. Conversations (L1) ──────────────────────────────────
  sl.registerLazySingleton<ConversationRemoteDataSource>(
    () => ConversationMockDataSource(),
  );
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllConversationUseCase(sl()));
  sl.registerLazySingleton(() => GetConversationUseCase(sl()));
  sl.registerLazySingleton(() => CreateConversationUseCase(sl()));
  sl.registerLazySingleton(() => UpdateConversationUseCase(sl()));
  sl.registerLazySingleton(() => DeleteConversationUseCase(sl()));
  sl.registerFactory<ConversationBloc>(
    () => ConversationBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 10. Orders (L3) ────────────────────────────────────────
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => OrderDomainService(repository: sl()));
  sl.registerLazySingleton(() => GetAllOrderUseCase(sl()));
  sl.registerLazySingleton(() => GetOrderUseCase(sl()));
  sl.registerLazySingleton(() => CreateOrderUseCase(sl()));
  sl.registerFactory<OrderBloc>(
    () => OrderBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      domainService: sl(),
      repository: sl(),
    ),
  );

  // ── 11. Payments (L1) ──────────────────────────────────────
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentMockDataSource(),
  );
  sl.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllPaymentUseCase(sl()));
  sl.registerLazySingleton(() => GetPaymentUseCase(sl()));
  sl.registerLazySingleton(() => CreatePaymentUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePaymentUseCase(sl()));
  sl.registerLazySingleton(() => DeletePaymentUseCase(sl()));
  sl.registerFactory<PaymentBloc>(
    () => PaymentBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 12. Notifications (L2) ─────────────────────────────────
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationMockDataSource(),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => NotificationTransitionGuard());
  sl.registerLazySingleton(
    () => NotificationDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllNotificationUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationUseCase(sl()));
  sl.registerLazySingleton(() => CreateNotificationUseCase(sl()));
  sl.registerLazySingleton(() => UpdateNotificationUseCase(sl()));
  sl.registerLazySingleton(() => DeleteNotificationUseCase(sl()));
  sl.registerFactory<NotificationBloc>(
    () => NotificationBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 13. Product Catalog (L1) ───────────────────────────────
  sl.registerLazySingleton<ProductCatalogRemoteDataSource>(
    () => ProductCatalogRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ProductCatalogRepository>(
    () => ProductCatalogRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllProductCatalogUseCase(sl()));
  sl.registerLazySingleton(() => GetProductCatalogUseCase(sl()));
  sl.registerLazySingleton(() => CreateProductCatalogUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProductCatalogUseCase(sl()));
  sl.registerLazySingleton(() => DeleteProductCatalogUseCase(sl()));
  sl.registerFactory<ProductCatalogBloc>(
    () => ProductCatalogBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 14. Promotion Feed (L1) ────────────────────────────────
  sl.registerLazySingleton<PromotionFeedRemoteDataSource>(
    () => PromotionFeedRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<PromotionFeedRepository>(
    () => PromotionFeedRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllPromotionFeedUseCase(sl()));
  sl.registerLazySingleton(() => GetPromotionFeedUseCase(sl()));
  sl.registerLazySingleton(() => CreatePromotionFeedUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePromotionFeedUseCase(sl()));
  sl.registerLazySingleton(() => DeletePromotionFeedUseCase(sl()));
  sl.registerFactory<PromotionFeedBloc>(
    () => PromotionFeedBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 15. Customer (L1) ──────────────────────────────────────
  sl.registerLazySingleton<CustomerRemoteDataSource>(
    () => CustomerRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllCustomerUseCase(sl()));
  sl.registerLazySingleton(() => GetCustomerUseCase(sl()));
  sl.registerLazySingleton(() => CreateCustomerUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCustomerUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCustomerUseCase(sl()));
  sl.registerFactory<CustomerBloc>(
    () => CustomerBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 16. Notification Inbox (L1) ────────────────────────────
  sl.registerLazySingleton<NotificationInboxRemoteDataSource>(
    () => NotificationInboxRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<NotificationInboxRepository>(
    () => NotificationInboxRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAllNotificationInboxUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationInboxUseCase(sl()));
  sl.registerLazySingleton(() => CreateNotificationInboxUseCase(sl()));
  sl.registerLazySingleton(() => UpdateNotificationInboxUseCase(sl()));
  sl.registerLazySingleton(() => DeleteNotificationInboxUseCase(sl()));
  sl.registerFactory<NotificationInboxBloc>(
    () => NotificationInboxBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
    ),
  );

  // ── 17. Visit (L2 — full BLoC) ────────────────────────────────────────────
  sl.registerLazySingleton<VisitRemoteDataSource>(
    () => VisitPharmaDataSource(
      dio: sl<Dio>(),
      storage: sl<SecureStorageService>(),
      // orgId is read lazily from secure storage on first API call.
      // Key 'org_id' must match what your AuthLocalDataSourceImpl writes on login.
    ),
  );
  sl.registerLazySingleton<VisitRepository>(
    () => VisitRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => VisitTransitionGuard());
  sl.registerLazySingleton(
    () => VisitDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllVisitUseCase(sl()));
  sl.registerLazySingleton(() => GetVisitUseCase(sl()));
  sl.registerLazySingleton(() => CreateVisitUseCase(sl())); // → check-in
  sl.registerLazySingleton(() => UpdateVisitUseCase(sl())); // → check-out
  // DeleteVisitUseCase — NOT registered. Officers cannot delete visits.
  sl.registerFactory<VisitBloc>(
    () => VisitBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 18. Weekly Plan (L2 — officer-scoped, full BLoC) ────────
  // PRODUCTION (real API — confirmed live):
  sl.registerLazySingleton<WeeklyPlanRemoteDataSource>(
    () => WeeklyPlanRemoteDataSourceImpl(dio: sl()),
  );
  // DEVELOPMENT (mock — uncomment to go offline):
  // sl.registerLazySingleton<WeeklyPlanRemoteDataSource>(
  //   () => WeeklyPlanMockDataSource(),
  // );
  sl.registerLazySingleton<WeeklyPlanRepository>(
    () => WeeklyPlanRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => WeeklyPlanDomainService(repository: sl()));
  sl.registerLazySingleton(() => GetAllWeeklyPlanUseCase(sl()));
  sl.registerLazySingleton(() => GetWeeklyPlanUseCase(sl()));
  sl.registerLazySingleton(() => CreateWeeklyPlanUseCase(sl()));
  sl.registerLazySingleton(() => UpdateWeeklyPlanUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWeeklyPlanUseCase(sl()));
  sl.registerFactory<WeeklyPlanBloc>(
    () => WeeklyPlanBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 19. Daily Report (L3 — full BLoC) ──────────────────────
  // PRODUCTION (real — active):
  sl.registerLazySingleton<DailyReportRemoteDataSource>(
    () => DailyReportRemoteDataSourceImpl(dio: sl(), orgContext: sl()),
  );
  // DEVELOPMENT (mock — swap when going offline):
  // sl.registerLazySingleton<DailyReportRemoteDataSource>(
  //   () => DailyReportMockDataSource(),
  // );
  sl.registerLazySingleton<DailyReportRepository>(
    () => DailyReportRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => DailyReportTransitionGuard());
  sl.registerLazySingleton(
    () => DailyReportDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllDailyReportUseCase(sl()));
  sl.registerLazySingleton(() => GetDailyReportUseCase(sl()));
  sl.registerLazySingleton(() => CreateDailyReportUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDailyReportUseCase(sl()));
  sl.registerLazySingleton(() => DeleteDailyReportUseCase(sl()));
  sl.registerFactory<DailyReportBloc>(
    () => DailyReportBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 20. Officer Dashboard ──────────────────────────────────
  sl.registerLazySingleton<VisitDataProvider>(
    () => VisitDataProviderImpl(repository: sl()),
  );
  sl.registerLazySingleton<WeeklyPlanDataProvider>(
    () => WeeklyPlanDataProviderImpl(repository: sl()),
  );
  sl.registerLazySingleton<DailyReportDataProvider>(
    () => DailyReportDataProviderImpl(repository: sl()),
  );
  sl.registerLazySingleton<CustomerDataProvider>(
    () => CustomerDataProviderImpl(repository: sl()),
  );
  sl.registerLazySingleton(
    () => GetOfficerDashboardUseCase(
      visitProvider: sl(),
      weekly_planProvider: sl(),
      daily_reportProvider: sl(),
      customerProvider: sl(),
    ),
  );
  sl.registerFactory<OfficerDashboardCubit>(
    () => OfficerDashboardCubit(getProjection: sl()),
  );

  // ── bottom of initDependencies() ──
  await sl.allReady();
}
