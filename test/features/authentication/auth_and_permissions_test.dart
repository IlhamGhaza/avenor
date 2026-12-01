import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/database_manager.dart';
import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/domain/ui_effect.dart';
import 'package:avenor/core/security/permission_service.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/security/session_service.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/features/authentication/domain/entities/auth_models.dart';
import 'package:avenor/features/authentication/domain/repositories/auth_repository.dart';
import 'package:avenor/features/authentication/presentation/shared/sign_in_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepo extends Mock implements AuthRepository {}

class _MemoryStore implements SecureStore {
  final Map<String, String> _data = {};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String> getOrCreateDbKey(String keyName) async => 'test-key';

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

void main() {
  setUp(() {
    Get.testMode = true;
    registerFallbackValue(
      const DevicePayload(
        deviceId: 'd1',
        platform: 'android',
        clientApp: 'field',
        appVersion: '1.0.0+1',
        deviceName: 'Test',
      ),
    );
  });

  tearDown(Get.reset);

  MeData _me({
    String orgRole = 'member',
    List<String> orgPerms = const [],
    List<String> projectRoles = const ['inspector'],
    List<String> projectPerms = const ['inspection.perform', 'defect.report'],
  }) {
    return MeData(
      user: const AuthUser(
        id: 'u1',
        email: 'inspector1@avenor.test',
        name: 'Rina Kusuma',
        locale: 'id',
        status: 'active',
      ),
      organizations: [
        MeOrganization(
          id: 'org1',
          name: 'PT Graha Nusantara',
          slug: 'graha',
          orgRole: orgRole,
          permissions: orgPerms,
          projects: [
            MeProject(
              projectId: 'p1',
              projectCode: 'AUR-TWR',
              projectName: 'Tower Aurora',
              roles: projectRoles,
              permissions: projectPerms,
            ),
          ],
        ),
      ],
    );
  }

  test('PermissionService checks flavor compatibility and shell priority', () async {
    final store = _MemoryStore();
    final cfg = AppConfig(
      flavor: AppFlavor.field,
      environment: AppEnvironment.dev,
      apiBaseUrl: Uri.parse('http://localhost:8080'),
      useFakeApi: false,
      enableHttpLogs: false,
    );
    final dbMgr = DatabaseManager(secureStore: store, useInMemoryForTests: true);
    final session = SessionService(
      secureStore: store,
      config: cfg,
      logger: AppLogger(variant: 'fieldDev'),
      dbManager: dbMgr,
    );
    final perms = PermissionService(session);

    await session.saveMe(_me());
    expect(perms.isCompatibleWithFlavor(AppFlavor.field), isTrue);
    expect(perms.isCompatibleWithFlavor(AppFlavor.admin), isFalse);
    expect(perms.resolveFieldShell(), FieldShellKind.inspector);
    expect(perms.can('inspection.perform', 'p1'), isTrue);
    expect(perms.can('project.manage', 'p1'), isFalse);

    await session.saveMe(
      _me(
        projectRoles: const ['contractor'],
        projectPerms: const ['repair.update'],
      ),
    );
    expect(perms.resolveFieldShell(), FieldShellKind.contractor);

    await session.saveMe(
      _me(
        projectRoles: const ['unit_owner'],
        projectPerms: const ['unit.view'],
      ),
    );
    expect(perms.resolveFieldShell(), FieldShellKind.owner);
    await dbMgr.close();
  });

  test('SignInController signs in, saves tokens, and navigates to shell', () async {
    final repo = _MockAuthRepo();
    final store = _MemoryStore();
    final cfg = AppConfig(
      flavor: AppFlavor.field,
      environment: AppEnvironment.dev,
      apiBaseUrl: Uri.parse('http://localhost:8080'),
      useFakeApi: false,
      enableHttpLogs: false,
    );
    final dbMgr = DatabaseManager(secureStore: store, useInMemoryForTests: true);
    final session = SessionService(
      secureStore: store,
      config: cfg,
      logger: AppLogger(variant: 'fieldDev'),
      dbManager: dbMgr,
    );
    final perms = PermissionService(session);

    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
        device: any(named: 'device'),
      ),
    ).thenAnswer(
      (_) async => const Ok(
        AuthTokens(
          accessToken: 'at',
          refreshToken: 'rt',
          expiresIn: 900,
          user: AuthUser(
            id: 'u1',
            email: 'inspector1@avenor.test',
            name: 'Rina Kusuma',
            locale: 'id',
            status: 'active',
          ),
        ),
      ),
    );
    when(() => repo.getMe()).thenAnswer((_) async => Ok(_me()));

    final ctrl = SignInController(
      authRepo: repo,
      session: session,
      permissions: perms,
      config: cfg,
      resolveShellRoute: () => '/field',
    );
    final effects = <UiEffect>[];
    ctrl.effects.stream.listen(effects.add);

    ctrl.emailController.text = 'inspector1@avenor.test';
    ctrl.passwordController.text = 'Avenor#Dev2026';
    await ctrl.signIn();
    await pumpEventQueue();

    expect(session.hasTokens, isTrue);
    expect(effects.single, isA<NavigateTo>());
    expect((effects.single as NavigateTo).route, '/field');
    ctrl.onClose();
    await dbMgr.close();
  });

  test('SignInController surfaces inline error on invalid credentials', () async {
    final repo = _MockAuthRepo();
    final store = _MemoryStore();
    final cfg = AppConfig(
      flavor: AppFlavor.field,
      environment: AppEnvironment.dev,
      apiBaseUrl: Uri.parse('http://localhost:8080'),
      useFakeApi: false,
      enableHttpLogs: false,
    );
    final dbMgr = DatabaseManager(secureStore: store, useInMemoryForTests: true);
    final session = SessionService(
      secureStore: store,
      config: cfg,
      logger: AppLogger(variant: 'fieldDev'),
      dbManager: dbMgr,
    );

    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
        device: any(named: 'device'),
      ),
    ).thenAnswer(
      (_) async => const Err(UnauthenticatedFailure(isInvalidCredentials: true)),
    );

    final ctrl = SignInController(
      authRepo: repo,
      session: session,
      permissions: PermissionService(session),
      config: cfg,
      resolveShellRoute: () => '/field',
    );
    ctrl.emailController.text = 'inspector1@avenor.test';
    ctrl.passwordController.text = 'wrong';
    await ctrl.signIn();

    expect(ctrl.formError.value, isNotNull);
    expect(session.hasTokens, isFalse);
    ctrl.onClose();
    await dbMgr.close();
  });
}
