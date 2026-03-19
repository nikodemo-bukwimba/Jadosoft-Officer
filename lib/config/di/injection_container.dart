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
import 'package:jado_lite/features/mobile_money/data/client/mobile_money_client.dart';
import 'package:jado_lite/features/mobile_money/data/client/mobile_money_mock_client.dart';
import 'package:jado_lite/features/mobile_money/domain/services/mobile_money_service.dart';
import 'package:jado_lite/features/mobile_money/presentation/cubit/mobile_money_cubit.dart';

// Products (L2)
import 'package:jado_lite/features/product/data/datasources/product_remote_datasource.dart';
import 'package:jado_lite/features/product/data/datasources/product_mock_datasource.dart';
import 'package:jado_lite/features/product/data/repositories/product_repository_impl.dart';
import 'package:jado_lite/features/product/domain/repositories/product_repository.dart';
import 'package:jado_lite/features/product/domain/usecases/get_all_product_usecase.dart';
import 'package:jado_lite/features/product/domain/usecases/get_product_usecase.dart';
import 'package:jado_lite/features/product/domain/usecases/create_product_usecase.dart';
import 'package:jado_lite/features/product/domain/usecases/update_product_usecase.dart';
import 'package:jado_lite/features/product/domain/usecases/delete_product_usecase.dart';
import 'package:jado_lite/features/product/domain/services/product_domain_service.dart';
import 'package:jado_lite/features/product/domain/guards/product_transition_guard.dart';
import 'package:jado_lite/features/product/presentation/bloc/product_bloc.dart';

// Promotions (L3)
import 'package:jado_lite/features/promotion/data/datasources/promotion_remote_datasource.dart';
import 'package:jado_lite/features/promotion/data/datasources/promotion_mock_datasource.dart';
import 'package:jado_lite/features/promotion/data/repositories/promotion_repository_impl.dart';
import 'package:jado_lite/features/promotion/domain/repositories/promotion_repository.dart';
import 'package:jado_lite/features/promotion/domain/usecases/get_all_promotion_usecase.dart';
import 'package:jado_lite/features/promotion/domain/usecases/get_promotion_usecase.dart';
import 'package:jado_lite/features/promotion/domain/usecases/create_promotion_usecase.dart';
import 'package:jado_lite/features/promotion/domain/usecases/update_promotion_usecase.dart';
import 'package:jado_lite/features/promotion/domain/usecases/delete_promotion_usecase.dart';
import 'package:jado_lite/features/promotion/domain/services/promotion_domain_service.dart';
import 'package:jado_lite/features/promotion/domain/guards/promotion_transition_guard.dart';
import 'package:jado_lite/features/promotion/presentation/bloc/promotion_bloc.dart';

// Conversations (L1)
import 'package:jado_lite/features/conversation/data/datasources/conversation_remote_datasource.dart';
import 'package:jado_lite/features/conversation/data/datasources/conversation_mock_datasource.dart';
import 'package:jado_lite/features/conversation/data/repositories/conversation_repository_impl.dart';
import 'package:jado_lite/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:jado_lite/features/conversation/domain/usecases/get_all_conversation_usecase.dart';
import 'package:jado_lite/features/conversation/domain/usecases/get_conversation_usecase.dart';
import 'package:jado_lite/features/conversation/domain/usecases/create_conversation_usecase.dart';
import 'package:jado_lite/features/conversation/domain/usecases/update_conversation_usecase.dart';
import 'package:jado_lite/features/conversation/domain/usecases/delete_conversation_usecase.dart';
import 'package:jado_lite/features/conversation/presentation/bloc/conversation_bloc.dart';

// Orders (L3)
import 'package:jado_lite/features/order/data/datasources/order_remote_datasource.dart';
import 'package:jado_lite/features/order/data/datasources/order_mock_datasource.dart';
import 'package:jado_lite/features/order/data/repositories/order_repository_impl.dart';
import 'package:jado_lite/features/order/domain/repositories/order_repository.dart';
import 'package:jado_lite/features/order/domain/usecases/get_all_order_usecase.dart';
import 'package:jado_lite/features/order/domain/usecases/get_order_usecase.dart';
import 'package:jado_lite/features/order/domain/usecases/create_order_usecase.dart';
import 'package:jado_lite/features/order/domain/usecases/update_order_usecase.dart';
import 'package:jado_lite/features/order/domain/usecases/delete_order_usecase.dart';
import 'package:jado_lite/features/order/domain/services/order_domain_service.dart';
import 'package:jado_lite/features/order/domain/guards/order_transition_guard.dart';
import 'package:jado_lite/features/order/presentation/bloc/order_bloc.dart';

// Payments (L1)
import 'package:jado_lite/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:jado_lite/features/payment/data/datasources/payment_mock_datasource.dart';
import 'package:jado_lite/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:jado_lite/features/payment/domain/repositories/payment_repository.dart';
import 'package:jado_lite/features/payment/domain/usecases/get_all_payment_usecase.dart';
import 'package:jado_lite/features/payment/domain/usecases/get_payment_usecase.dart';
import 'package:jado_lite/features/payment/domain/usecases/create_payment_usecase.dart';
import 'package:jado_lite/features/payment/domain/usecases/update_payment_usecase.dart';
import 'package:jado_lite/features/payment/domain/usecases/delete_payment_usecase.dart';
import 'package:jado_lite/features/payment/presentation/bloc/payment_bloc.dart';

// Notifications (L2)
import 'package:jado_lite/features/notification/data/datasources/notification_remote_datasource.dart';
import 'package:jado_lite/features/notification/data/datasources/notification_mock_datasource.dart';
import 'package:jado_lite/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:jado_lite/features/notification/domain/repositories/notification_repository.dart';
import 'package:jado_lite/features/notification/domain/usecases/get_all_notification_usecase.dart';
import 'package:jado_lite/features/notification/domain/usecases/get_notification_usecase.dart';
import 'package:jado_lite/features/notification/domain/usecases/create_notification_usecase.dart';
import 'package:jado_lite/features/notification/domain/usecases/update_notification_usecase.dart';
import 'package:jado_lite/features/notification/domain/usecases/delete_notification_usecase.dart';
import 'package:jado_lite/features/notification/domain/services/notification_domain_service.dart';
import 'package:jado_lite/features/notification/domain/guards/notification_transition_guard.dart';
import 'package:jado_lite/features/notification/presentation/bloc/notification_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── 1. Infrastructure ──────────────────────────────────────
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl<FlutterSecureStorage>()),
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
  // Kept for: profile cache, order drafts (future), offline catalogue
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
    () => ProfileRepositoryImpl(
      remote: sl<ProfileRemoteDataSource>(),
      cacheDao: sl<ProfileCacheDao>(),
      storage: sl<SecureStorageService>(),
    ),
  );
  sl.registerLazySingleton(() => GetProfileUseCase(sl<ProfileRepository>()));
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(sl<GetProfileUseCase>()),
  );

  // ── 5. Mobile Money (L5) ───────────────────────────────────
  // DEVELOPMENT — swap for MobileMoneyClientImpl(dio: sl()) when API ready
  sl.registerLazySingleton<MobileMoneyClient>(() => MobileMoneyMockClient());
  sl.registerLazySingleton(() => MobileMoneyService(client: sl()));
  sl.registerFactory<MobileMoneyCubit>(
    () => MobileMoneyCubit(service: sl()),
  );

  // ── 6. Products (L2) ───────────────────────────────────────
  // DEVELOPMENT — swap for ProductRemoteDataSourceImpl(dio: sl()) when API ready
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductMockDataSource(),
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

  // ── 7. Promotions (L3) ─────────────────────────────────────
  // DEVELOPMENT — swap for PromotionRemoteDataSourceImpl(dio: sl()) when API ready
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

  // ── 8. Conversations (L1) ──────────────────────────────────
  // DEVELOPMENT — swap for ConversationRemoteDataSourceImpl(dio: sl()) when API ready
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

  // ── 9. Orders (L3) ─────────────────────────────────────────
  // DEVELOPMENT — swap for OrderRemoteDataSourceImpl(dio: sl()) when API ready
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderMockDataSource(),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => OrderTransitionGuard());
  sl.registerLazySingleton(
    () => OrderDomainService(repository: sl(), guard: sl()),
  );
  sl.registerLazySingleton(() => GetAllOrderUseCase(sl()));
  sl.registerLazySingleton(() => GetOrderUseCase(sl()));
  sl.registerLazySingleton(() => CreateOrderUseCase(sl()));
  sl.registerLazySingleton(() => UpdateOrderUseCase(sl()));
  sl.registerLazySingleton(() => DeleteOrderUseCase(sl()));
  sl.registerFactory<OrderBloc>(
    () => OrderBloc(
      getAllUseCase: sl(),
      getUseCase: sl(),
      createUseCase: sl(),
      updateUseCase: sl(),
      deleteUseCase: sl(),
      domainService: sl(),
    ),
  );

  // ── 10. Payments (L1) ──────────────────────────────────────
  // DEVELOPMENT — swap for PaymentRemoteDataSourceImpl(dio: sl()) when API ready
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

  // ── 11. Notifications (L2) ─────────────────────────────────
  // DEVELOPMENT — swap for NotificationRemoteDataSourceImpl(dio: sl()) when API ready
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
}