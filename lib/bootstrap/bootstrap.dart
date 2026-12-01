import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../app/avenor_app.dart';
import '../app/shared_routes.dart';
import '../core/config/app_config.dart';
import '../core/database/database_manager.dart';
import '../core/network/api_client.dart';
import '../core/security/biometric_lock_service.dart';
import '../core/security/permission_service.dart';
import '../core/security/secure_store.dart';
import '../core/security/security_hardening.dart';
import '../core/security/session_service.dart';
import '../core/services/app_logger.dart';
import '../core/services/app_preferences.dart';
import '../core/services/crash_reporter.dart';
import '../core/services/server_clock.dart';
import '../core/sync/sync_coordinator.dart';
import '../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../features/authentication/data/repositories/auth_repository_impl.dart';

/// Application bootstrap sequence (`FLUTTER_ARCHITECTURE.md` §6).
Future<void> bootstrap(
  AppFlavor flavor, {
  List<GetPage<dynamic>>? pages,
  String initialRoute = SharedRoutes.splash,
  HttpClientAdapter? remoteAdapterOverride,
  Widget Function(VoidCallback onToggleTheme, bool isDark)? devHomeBuilder,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment(flavor);
  if (config.environment != AppEnvironment.dev &&
      remoteAdapterOverride != null) {
    throw StateError('Fake API is only allowed in dev (ADR-009).');
  }

  final logger = AppLogger(variant: config.variantName);
  final crashReporter = LoggingCrashReporter(
    variant: config.variantName,
    logger: logger,
  )..installGlobalHandlers();

  final secureStore = FlutterSecureStore();
  final serverClock = ServerClock();
  final dbManager = DatabaseManager(secureStore: secureStore);
  final session = SessionService(
    secureStore: secureStore,
    config: config,
    logger: logger,
    dbManager: dbManager,
  );
  final permissions = PermissionService(session);
  final apiClient = ApiClient(
    config: config,
    authProvider: session,
    serverClock: serverClock,
    adapter: remoteAdapterOverride,
  );
  if (remoteAdapterOverride == null && config.tlsCertPins.isNotEmpty) {
    TlsPinningPolicy(config.tlsCertPins).configureDio(
      apiClient.raw,
      expectedHost: config.apiBaseUrl.host,
    );
  }
  final deviceIntegrity = DeviceIntegrityService(
    logger: logger,
    crashReporter: crashReporter,
  )..checkAndReport();
  final screenProtection = ScreenProtectionService();
  final authRepo = AuthRepositoryImpl(AuthRemoteDataSource(apiClient.raw));
  session.attachAuthRepository(
    authRepo,
    onSessionExpired: () => Get.offAllNamed<void>(SharedRoutes.signIn),
  );

  final preferences = AppPreferences(store: secureStore, apiClient: apiClient);
  await preferences.restore();
  final biometricLock = BiometricLockService(secureStore: secureStore);
  await biometricLock.restore();

  Get.put<AppConfig>(config, permanent: true);
  Get.put<AppLogger>(logger, permanent: true);
  Get.put<CrashReporter>(crashReporter, permanent: true);
  Get.put<SecureStore>(secureStore, permanent: true);
  Get.put<ServerClock>(serverClock, permanent: true);
  Get.put<DatabaseManager>(dbManager, permanent: true);
  Get.put<SessionService>(session, permanent: true);
  Get.put<PermissionService>(permissions, permanent: true);
  Get.put<ApiClient>(apiClient, permanent: true);
  Get.put<AppPreferences>(preferences, permanent: true);
  Get.put<BiometricLockService>(biometricLock, permanent: true);
  Get.put<DeviceIntegrityService>(deviceIntegrity, permanent: true);
  Get.put<ScreenProtectionService>(screenProtection, permanent: true);
  Get.put<SyncCoordinator>(
    SyncCoordinator(
      dbManager: dbManager,
      apiClient: apiClient,
      session: session,
    ),
    permanent: true,
  );

  logger.info('app_bootstrapped', {'variant': config.variantName});

  runApp(
    AvenorApp(
      config: config,
      pages: pages,
      initialRoute: initialRoute,
      preferences: preferences,
      devHomeBuilder: devHomeBuilder,
    ),
  );
}
