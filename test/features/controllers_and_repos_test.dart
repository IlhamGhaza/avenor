import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/database_manager.dart';
import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/domain/ui_effect.dart';
import 'package:avenor/core/domain/view_state.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/security/session_service.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/features/authentication/domain/entities/auth_models.dart';
import 'package:avenor/features/authentication/domain/repositories/auth_repository.dart';
import 'package:avenor/features/authentication/presentation/shared/profile_controller.dart';
import 'package:avenor/features/projects/domain/entities/project_models.dart';
import 'package:avenor/features/projects/domain/repositories/project_repository.dart';
import 'package:avenor/features/projects/presentation/admin/admin_projects_controllers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';

class _MockProjectRepo extends Mock implements ProjectRepository {}

class _MockAuthRepo extends Mock implements AuthRepository {}

Project _sampleProject({String id = 'p-1'}) => Project(
      id: id,
      code: 'MM-01',
      name: 'Menara Menteng',
      address: 'Jl. Menteng Raya, Jakarta Pusat',
      version: 2,
    );

void main() {
  setUpAll(() {
    registerFallbackValue(const ProjectSettings());
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(Get.reset);

  group('AdminOverviewController', () {
    test('loads projects, buildings, analytics, applies/clears filters, handles empty & error', () async {
      final repo = _MockProjectRepo();
      when(() => repo.listProjects()).thenAnswer((_) async => Ok([_sampleProject()]));
      when(() => repo.listBuildings('p-1')).thenAnswer(
        (_) async => const Ok([
          Building(id: 'b-1', projectId: 'p-1', name: 'Tower A', sortOrder: 1),
        ]),
      );
      when(
        () => repo.getAnalyticsOverview(
          'p-1',
          buildingId: any(named: 'buildingId'),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer(
        (_) async => const Ok(
          AnalyticsOverview(
            asOf: '2026-12-01T10:00:00Z',
            inspectionsScheduled: 4,
            inspectionsCompleted: 12,
            inspectionsAwaitingReview: 2,
            openDefectsCritical: 1,
            openDefectsMajor: 3,
            openDefectsMinor: 5,
            openDefectsCosmetic: 2,
            overdueDefects: 2,
            readyForHandover: 9,
          ),
        ),
      );

      final c = AdminOverviewController(repo);
      await c.load();
      expect(c.state.value, isA<Success<AnalyticsOverview>>());
      expect(c.buildings.length, 1);
      expect(c.hasActiveFilters, isFalse);

      await c.selectBuilding('b-1');
      expect(c.hasActiveFilters, isTrue);

      await c.setDatePreset('7d');
      expect(c.fromDate.value, isNotNull);
      await c.setDatePreset('30d');
      await c.setDatePreset('90d');
      await c.setDatePreset('all');
      expect(c.fromDate.value, isNull);

      await c.setCustomDateRange(DateTime.utc(2026, 11, 1), DateTime.utc(2026, 12, 1));
      expect(c.datePreset.value, 'custom');
      expect(c.fromDate.value, '2026-11-01');
      expect(c.toDate.value, '2026-12-01');

      await c.clearFilters();
      expect(c.hasActiveFilters, isFalse);

      await c.selectProject('p-1');
      expect(c.selectedProjectId.value, 'p-1');

      // Empty projects
      when(() => repo.listProjects()).thenAnswer((_) async => const Ok([]));
      await c.load();
      expect(c.state.value, isA<Empty<AnalyticsOverview>>());

      // Failure
      when(() => repo.listProjects()).thenAnswer((_) async => const Err(NetworkFailure()));
      await c.load();
      expect(c.state.value, isA<Failure<AnalyticsOverview>>());

      c.onClose();
    });
  });

  group('AdminProjectsController', () {
    test('loads, creates project (with UiEffect), and handles failure', () async {
      final repo = _MockProjectRepo();
      when(() => repo.listProjects()).thenAnswer((_) async => Ok([_sampleProject()]));
      when(
        () => repo.createProject(
          id: any(named: 'id'),
          code: any(named: 'code'),
          name: any(named: 'name'),
          address: any(named: 'address'),
        ),
      ).thenAnswer((_) async => Ok(_sampleProject(id: 'p-2')));

      final c = AdminProjectsController(repo);
      final effects = <UiEffect>[];
      final sub = c.effects.stream.listen(effects.add);

      await c.load();
      expect(c.state.value, isA<Success<List<Project>>>());

      await c.createProject(code: 'KR-01', name: 'Kemang Residence');
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowMessage>());

      when(
        () => repo.createProject(
          id: any(named: 'id'),
          code: any(named: 'code'),
          name: any(named: 'name'),
          address: any(named: 'address'),
        ),
      ).thenAnswer((_) async => const Err(ForbiddenFailure()));
      await c.createProject(code: 'KR-02', name: 'Forbidden');
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowFailure>());

      await sub.cancel();
      c.onClose();
    });
  });

  group('AdminProjectTreeController', () {
    test('loads tree, adds building/floor/unitType, updates settings & emits errors', () async {
      final repo = _MockProjectRepo();
      when(() => repo.getProject('p-1')).thenAnswer((_) async => Ok(_sampleProject()));
      when(() => repo.listUnitTypes('p-1')).thenAnswer(
        (_) async => const Ok([
          UnitType(
            id: 'ut-1',
            projectId: 'p-1',
            name: '2BR',
            areaSqm: 68,
            roomNames: ['Ruang Tamu'],
          ),
        ]),
      );
      when(() => repo.listUnits('p-1')).thenAnswer(
        (_) async => const Ok([PropertyUnit(id: 'u-1', projectId: 'p-1', code: 'A-1203')]),
      );
      when(() => repo.listBuildings('p-1')).thenAnswer(
        (_) async => const Ok([Building(id: 'b-1', projectId: 'p-1', name: 'Tower A')]),
      );
      when(() => repo.listFloors('b-1')).thenAnswer(
        (_) async => const Ok([
          Floor(id: 'f-1', buildingId: 'b-1', label: 'Lantai 12', levelIndex: 12),
        ]),
      );
      when(
        () => repo.createBuilding(
          projectId: 'p-1',
          id: any(named: 'id'),
          name: any(named: 'name'),
          sortOrder: any(named: 'sortOrder'),
        ),
      ).thenAnswer((_) async => const Ok(Building(id: 'b-2', projectId: 'p-1', name: 'Tower B')));
      when(
        () => repo.createFloor(
          buildingId: 'b-1',
          id: any(named: 'id'),
          label: any(named: 'label'),
          levelIndex: any(named: 'levelIndex'),
        ),
      ).thenAnswer(
        (_) async => const Ok(
          Floor(id: 'f-2', buildingId: 'b-1', label: 'Lantai 14', levelIndex: 14),
        ),
      );
      when(
        () => repo.createUnitType(
          projectId: 'p-1',
          id: any(named: 'id'),
          name: any(named: 'name'),
          areaSqm: any(named: 'areaSqm'),
          roomNames: any(named: 'roomNames'),
        ),
      ).thenAnswer(
        (_) async => const Ok(
          UnitType(
            id: 'ut-2',
            projectId: 'p-1',
            name: '3BR',
            areaSqm: 96,
            roomNames: ['Ruang Tamu', 'Kamar Tidur 1'],
          ),
        ),
      );
      when(
        () => repo.updateProject(
          projectId: 'p-1',
          expectedVersion: any(named: 'expectedVersion'),
          settings: any(named: 'settings'),
        ),
      ).thenAnswer((_) async => Ok(_sampleProject()));

      final c = AdminProjectTreeController(repo, 'p-1');
      final effects = <UiEffect>[];
      final sub = c.effects.stream.listen(effects.add);

      await c.load();
      expect(c.state.value, isA<Success<List<Building>>>());
      expect(c.floorsByBuilding['b-1']?.length, 1);

      await c.addBuilding('Tower B');
      await c.addFloor('b-1', 'Lantai 14', 14);
      await c.addUnitType('3BR', 96, const ['Ruang Tamu', 'Kamar Tidur 1']);
      await c.updateSettings(const ProjectSettings(requirePmClose: true));
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowMessage>());

      when(() => repo.listBuildings('p-1')).thenAnswer((_) async => const Err(NetworkFailure()));
      await c.load();
      expect(c.state.value, isA<Failure<List<Building>>>());

      await sub.cancel();
      c.onClose();
    });
  });

  group('AdminBulkUnitsController & AdminSlaController', () {
    test('AdminBulkUnitsController runs dryRun and commit', () async {
      final repo = _MockProjectRepo();
      when(() => repo.listBuildings('p-1')).thenAnswer(
        (_) async => const Ok([Building(id: 'b-1', projectId: 'p-1', name: 'Tower A')]),
      );
      when(() => repo.listUnitTypes('p-1')).thenAnswer(
        (_) async => const Ok([
          UnitType(
            id: 'ut-1',
            projectId: 'p-1',
            name: '2BR',
            areaSqm: 68,
            roomNames: ['Ruang Tamu'],
          ),
        ]),
      );
      when(
        () => repo.bulkCreateUnits(
          projectId: 'p-1',
          dryRun: any(named: 'dryRun'),
          buildingId: 'b-1',
          floorFrom: 1,
          floorTo: 2,
          numberFrom: 1,
          numberTo: 2,
          pad: 2,
          codePattern: 'A-{floor}{num}',
          unitTypeId: 'ut-1',
        ),
      ).thenAnswer(
        (_) async => const Ok([
          BulkUnitItemResult(code: 'A-0101', status: 'would_create'),
        ]),
      );

      final c = AdminBulkUnitsController(repo, 'p-1');
      c.onInit();
      await Future<void>.delayed(Duration.zero);
      final effects = <UiEffect>[];
      final sub = c.effects.stream.listen(effects.add);

      await c.runBulk(
        dryRun: true,
        floorFrom: 1,
        floorTo: 2,
        numberFrom: 1,
        numberTo: 2,
        codePattern: 'A-{floor}{num}',
      );
      expect(c.previewResults.length, 1);
      expect(effects, isEmpty);

      await c.runBulk(
        dryRun: false,
        floorFrom: 1,
        floorTo: 2,
        numberFrom: 1,
        numberTo: 2,
        codePattern: 'A-{floor}{num}',
      );
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowMessage>());

      await sub.cancel();
      c.onClose();
    });

    test('AdminSlaController updates hours, escalation rules, and saves', () async {
      final repo = _MockProjectRepo();
      when(() => repo.listProjects()).thenAnswer((_) async => Ok([_sampleProject()]));
      when(() => repo.getSla('p-1')).thenAnswer(
        (_) async => const Ok([
          SlaPolicy(severity: 'critical', hours: 24),
          SlaPolicy(severity: 'major', hours: 72),
        ]),
      );
      when(() => repo.updateSla('p-1', any())).thenAnswer(
        (inv) async => Ok(inv.positionalArguments[1] as List<SlaPolicy>),
      );

      final c = AdminSlaController(repo);
      c.onInit();
      await Future<void>.delayed(Duration.zero);
      final effects = <UiEffect>[];
      final sub = c.effects.stream.listen(effects.add);

      c.updateHours('critical', 12);
      expect(c.policies.first.hours, 12);

      c.addEscalationRule(
        'critical',
        const SlaEscalationRule(
          level: 1,
          afterOverdueHours: 4,
          notifyRoles: ['project_manager'],
        ),
      );
      expect(c.policies.first.escalation.length, 1);

      c.removeEscalationRule('critical', 0);
      expect(c.policies.first.escalation, isEmpty);

      await c.save();
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowMessage>());

      await sub.cancel();
      c.onClose();
    });
  });

  group('ProfileController', () {
    test('loads sessions, revokes session, updates profile, changes password', () async {
      final authRepo = _MockAuthRepo();
      final store = InMemorySecureStore();
      final session = SessionService(
        secureStore: store,
        config: AppConfig(
          flavor: AppFlavor.field,
          environment: AppEnvironment.dev,
          apiBaseUrl: Uri.parse('https://api.avenor.test'),
          useFakeApi: false,
          enableHttpLogs: false,
        ),
        logger: AppLogger(variant: 'fieldDev'),
        dbManager: DatabaseManager(
          secureStore: store,
          useInMemoryForTests: true,
        ),
      );
      await session.saveMe(
        const MeData(
          user: AuthUser(
            id: 'u-1',
            email: 'budi@avenor.id',
            name: 'Budi Santoso',
            locale: 'id',
            status: 'active',
            phone: '+628111',
          ),
          organizations: [],
        ),
      );

      when(() => authRepo.listSessions()).thenAnswer(
        (_) async => const Ok([
          UserSession(
            id: 's-1',
            deviceId: 'd-1',
            platform: 'android',
            deviceName: 'Pixel 8',
            clientApp: 'field',
            appVersion: '1.0.0+1',
            createdAt: '2026-12-01T08:00:00Z',
            lastUsedAt: '2026-12-01T10:00:00Z',
            expiresAt: '2026-12-31T10:00:00Z',
            isCurrent: true,
          ),
          UserSession(
            id: 's-2',
            deviceId: 'd-2',
            platform: 'ios',
            deviceName: 'iPad Air',
            clientApp: 'admin',
            appVersion: '1.0.0+1',
            createdAt: '2026-11-30T08:00:00Z',
            lastUsedAt: '2026-11-30T08:00:00Z',
            expiresAt: '2026-12-31T10:00:00Z',
            isCurrent: false,
          ),
        ]),
      );
      when(() => authRepo.revokeSession('s-2')).thenAnswer((_) async => const Ok(null));
      when(() => authRepo.updateMe(name: any(named: 'name'), phone: any(named: 'phone')))
          .thenAnswer(
        (_) async => const Ok(
          AuthUser(
            id: 'u-1',
            email: 'budi@avenor.id',
            name: 'Budi S.',
            locale: 'id',
            status: 'active',
          ),
        ),
      );
      when(
        () => authRepo.changePassword(
          currentPassword: any(named: 'currentPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async => const Ok(null));

      final c = ProfileController(authRepo, session);
      final effects = <UiEffect>[];
      final sub = c.effects.stream.listen(effects.add);

      c.onInit();
      await Future<void>.delayed(Duration.zero);
      expect(c.sessionsState.value, isA<Success<List<UserSession>>>());
      expect(c.nameController.text, 'Budi Santoso');

      await c.revokeSession('s-2');
      await Future<void>.delayed(Duration.zero);
      expect(effects.last, isA<ShowMessage>());

      c.nameController.text = 'Budi S.';
      c.phoneController.text = '';
      await c.saveProfile();
      expect(session.me.value?.user.name, 'Budi S.');

      // Short password rejected without calling repo
      c.currentPasswordController.text = 'oldpass1234';
      c.newPasswordController.text = 'short';
      await c.changePassword();
      verifyNever(
        () => authRepo.changePassword(
          currentPassword: any(named: 'currentPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      );

      c.newPasswordController.text = 'NewSecurePass2026!';
      await c.changePassword();
      expect(c.currentPasswordController.text, isEmpty);
      expect(c.newPasswordController.text, isEmpty);

      await sub.cancel();
      c.onClose();
    });
  });
}
