import 'dart:convert';
import 'dart:typed_data';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/database_manager.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/l10n/app_localizations.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/security/permission_service.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/security/security_hardening.dart';
import 'package:avenor/core/security/session_service.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/core/services/crash_reporter.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:avenor/features/audit/data/repositories/audit_repository_impl.dart';
import 'package:avenor/features/audit/presentation/admin/admin_audit_page.dart';
import 'package:avenor/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:avenor/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:avenor/features/authentication/domain/entities/auth_models.dart';
import 'package:avenor/features/authentication/presentation/shared/profile_controller.dart';
import 'package:avenor/features/authentication/presentation/shared/profile_page.dart';
import 'package:avenor/features/defects/data/repositories/defect_repository_impl.dart';
import 'package:avenor/features/defects/domain/entities/defect_models.dart';
import 'package:avenor/features/defects/presentation/admin/admin_defects_page.dart';
import 'package:avenor/features/members/data/repositories/member_repository_impl.dart';
import 'package:avenor/features/members/presentation/admin/admin_org_settings_page.dart';
import 'package:avenor/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:avenor/features/projects/data/repositories/project_repository_impl.dart';
import 'package:avenor/features/projects/domain/entities/project_models.dart';
import 'package:avenor/features/projects/presentation/admin/admin_contractor_analytics_page.dart';
import 'package:avenor/features/projects/presentation/admin/admin_projects_controllers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Map<String, dynamic> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final payload = handler(options);
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeAuthProvider implements AuthTokenProvider {
  @override
  Future<String?> getAccessToken() async => 'access-tok';

  @override
  Future<String?> getOrganizationId() async => 'org-1';

  @override
  Future<void> onSessionInvalidated() async {}

  @override
  Future<String?> refreshAccessToken() async => null;
}

class _MemoryStore implements SecureStore {
  final _map = <String, String>{};
  @override
  Future<void> delete(String key) async => _map.remove(key);
  @override
  Future<void> deleteAll() async => _map.clear();
  @override
  Future<String> getOrCreateDbKey(String scopeKey) async =>
      _map.putIfAbsent('db_$scopeKey', () => 'test-db-key-32-bytes-placeholder');
  @override
  Future<String?> read(String key) async => _map[key];
  @override
  Future<void> write(String key, String value) async => _map[key] = value;
}

class _RecordingCrashReporter implements CrashReporter {
  final List<Object> errors = [];
  @override
  void installGlobalHandlers() {}
  @override
  void recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) =>
      errors.add(error);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  group('Phase 4 — Enterprise operations (M4-01..M4-07)', () {
    test('M4-01: AuditRepositoryImpl queries filters & cursor pagination', () async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/projects/p-1/audit') {
          return {
            'data': [
              {
                'id': 42,
                'action': 'defect.escalated',
                'resource_type': 'defect',
                'resource_id': 'd-1',
                'actor_name': 'Budi PM',
                'from_state': 'assigned',
                'to_state': 'in_progress',
                'changes': {
                  'escalation_level': [0, 1],
                },
                'metadata': {'client_app': 'admin'},
                'owner_visible': false,
                'created_at': '2026-12-01T10:00:00Z',
              },
            ],
            'meta': {'next_cursor': 'cur-42', 'has_more': true},
          };
        }
        return {'data': []};
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final repo = AuditRepositoryImpl(dio);

      final res = await repo.listProjectAudit(
        'p-1',
        resourceType: 'defect',
        action: 'defect.escalated',
      );
      expect(res, isA<Ok<dynamic>>());
      final page = (res as Ok).value;
      expect(page.items.length, 1);
      expect(page.items.first.action, 'defect.escalated');
      expect(page.items.first.hasTransition, isTrue);
      expect(page.nextCursor, 'cur-42');
      expect(page.hasMore, isTrue);

      final req = adapter.requests.single;
      expect(req.queryParameters['filter[resource_type]'], 'defect');
      expect(req.queryParameters['filter[action]'], 'defect.escalated');
    });

    testWidgets('M4-01: AdminAuditPage renders entries and transition chips',
        (tester) async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/projects') {
          return {
            'data': [
              {'id': 'p-1', 'code': 'AVN', 'name': 'Avenor Heights'},
            ],
          };
        }
        if (opts.path == '/v1/projects/p-1/audit') {
          return {
            'data': [
              {
                'id': 101,
                'action': 'handover.approved_pm',
                'resource_type': 'handover',
                'resource_id': 'h-1',
                'actor_name': 'Sinta PM',
                'from_state': 'inspector_approved',
                'to_state': 'pm_approved',
                'created_at': '2026-12-01T09:15:00Z',
              },
            ],
            'meta': {'has_more': false},
          };
        }
        return {'data': []};
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final auditRepo = AuditRepositoryImpl(dio);
      final projectRepo = ProjectRepositoryImpl(ProjectRemoteDataSource(dio));
      Get.put(AdminAuditController(auditRepo, projectRepo));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const AdminAuditPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('handover.approved_pm'), findsOneWidget);
      expect(find.text('inspector_approved → pm_approved'), findsOneWidget);
    });

    test('M4-02: SlaPolicy serializes escalation rules & Defect parses real avenor-be fields',
        () {
      final policy = SlaPolicy.fromJson({
        'severity': 'critical',
        'hours': 24,
        'escalation': [
          {
            'after_overdue_hours': 12,
            'level': 1,
            'notify_roles': ['project_manager', 'org_admin'],
          },
        ],
      });
      expect(policy.hours, 24);
      expect(policy.escalation.length, 1);
      expect(policy.escalation.first.level, 1);
      expect(policy.escalation.first.afterOverdueHours, 12);
      expect(policy.toJson()['escalation'], isA<List<dynamic>>());

      final defect = Defect.fromJson({
        'id': 'def-1',
        'project_id': 'p-1',
        'unit_id': 'u-1',
        'code': 'DEF-001',
        'title': 'Water leak under vanity sink',
        'category': 'plumbing',
        'severity': 'critical',
        'status': 'assigned',
        'deadline': '2026-12-02T00:00:00Z',
        'escalation_level': 2,
        'attempt': 3,
        'assignee': {
          'company_id': 'cc-1',
          'company_name': 'PT Karya Mandiri',
          'technician_user_id': 'u-tech',
        },
      });
      expect(defect.deadlineAt, '2026-12-02T00:00:00Z');
      expect(defect.escalationLevel, 2);
      expect(defect.attemptCount, 3);
      expect(defect.assigneeCompanyId, 'cc-1');
      expect(defect.assigneeCompanyName, 'PT Karya Mandiri');
    });

    testWidgets('M4-03: AdminContractorAnalyticsPage renders metrics and empty-SLA note',
        (tester) async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/projects') {
          return {
            'data': [
              {'id': 'p-1', 'code': 'AVN', 'name': 'Avenor Heights'},
            ],
          };
        }
        if (opts.path == '/v1/projects/p-1/analytics/contractors') {
          return {
            'data': {
              'project_id': 'p-1',
              'as_of': '2026-12-01T10:00:00Z',
              'contractors': [
                {
                  'contractor_company_id': 'cc-1',
                  'company_name': 'PT Karya Mandiri',
                  'assigned_total': 14,
                  'open_count': 4,
                  'closed_count': 10,
                  'overdue_count': 1,
                  'on_time_closed_count': 9,
                  'sla_compliance_rate': 0.9,
                  'avg_resolution_hours': 18.5,
                  'rework_count': 1,
                  'rework_rate': 0.1,
                },
                {
                  'contractor_company_id': 'cc-2',
                  'company_name': 'CV Baru Mulai',
                  'assigned_total': 2,
                  'open_count': 2,
                  'closed_count': 0,
                  'overdue_count': 0,
                  'on_time_closed_count': 0,
                },
              ],
            },
          };
        }
        return {'data': []};
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final repo = ProjectRepositoryImpl(ProjectRemoteDataSource(dio));
      Get.put(AdminContractorAnalyticsController(repo));

      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const AdminContractorAnalyticsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PT Karya Mandiri'), findsOneWidget);
      expect(find.textContaining('90%'), findsOneWidget);
      expect(find.text('18.5h'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('CV Baru Mulai'), 200);
      expect(find.text('CV Baru Mulai'), findsOneWidget);
      expect(
        find.textContaining('Not enough closed defects'),
        findsOneWidget,
      );
    });

    test('M4-04: AnalyticsOverview parses real avenor-be metric arrays & forwards filters',
        () async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/projects/p-1/analytics/overview') {
          return {
            'data': {
              'project_id': 'p-1',
              'as_of': '2026-12-01T10:00:00Z',
              'units': [
                {'key': 'total', 'value': 120},
                {'key': 'ready_for_handover', 'value': 18},
                {'key': 'handed_over', 'value': 10},
              ],
              'inspections': [
                {'key': 'scheduled', 'value': 12},
                {'key': 'submitted', 'value': 5},
                {'key': 'approved', 'value': 40},
              ],
              'defects': [
                {'key': 'open', 'value': 23},
                {'key': 'overdue', 'value': 4},
                {'key': 'critical_open', 'value': 3},
              ],
            },
          };
        }
        return {'data': []};
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final repo = ProjectRepositoryImpl(ProjectRemoteDataSource(dio));

      final res = await repo.getAnalyticsOverview(
        'p-1',
        buildingId: 'b-1',
        from: '2026-11-01',
        to: '2026-12-01',
      );
      final overview = (res as Ok<AnalyticsOverview>).value;
      expect(overview.totalUnits, 120);
      expect(overview.readyForHandover, 18);
      expect(overview.inspectionsAwaitingReview, 5);
      expect(overview.totalOpenDefects, 23);
      expect(overview.overdueDefects, 4);
      expect(overview.openDefectsCritical, 3);

      final req = adapter.requests.single;
      expect(req.queryParameters['building_id'], 'b-1');
      expect(req.queryParameters['from'], '2026-11-01');
      expect(req.queryParameters['to'], '2026-12-01');
    });

    testWidgets('M4-04/M4-02: AdminDefectsPage forwards filters & shows escalation badge',
        (tester) async {
      final adapter = _StubAdapter((opts) {
        return {
          'data': [
            {
              'id': 'def-1',
              'project_id': 'p-1',
              'unit_id': 'u-1',
              'unit_code': 'A-1203',
              'code': 'DEF-101',
              'title': 'Hairline crack on bathroom wall tile',
              'category': 'finishing',
              'severity': 'critical',
              'status': 'assigned',
              'escalation_level': 2,
            },
          ],
        };
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final memStore = _MemoryStore();
      final session = SessionService(
        secureStore: memStore,
        config: AppConfig(
          flavor: AppFlavor.admin,
          environment: AppEnvironment.dev,
          apiBaseUrl: Uri.parse('https://api.example.test'),
          useFakeApi: false,
          enableHttpLogs: false,
        ),
        logger: AppLogger(variant: 'adminDev'),
        dbManager: DatabaseManager(secureStore: memStore),
      );
      Get.put(PermissionService(session));
      Get.put(
        AdminDefectsController(
          DefectRepositoryImpl(dio),
          initialProjectId: 'p-1',
          initialAssigneeCompanyId: 'cc-1',
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const AdminDefectsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hairline crack on bathroom wall tile'), findsOneWidget);
      expect(find.text('L2'), findsOneWidget);
      expect(
        adapter.requests.first.queryParameters['filter[assignee_company_id]'],
        'cc-1',
      );
    });

    testWidgets('M4-05: Sessions management omits X-Organization-Id and revokes session',
        (tester) async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/me/sessions' && opts.method == 'GET') {
          return {
            'data': [
              {
                'id': 'sess-current',
                'client_app': 'admin',
                'platform': 'android',
                'device_id': 'dev-1',
                'device_name': 'Pixel 9 Pro',
                'ip': '10.0.0.5',
                'created_at': '2026-12-01T08:00:00Z',
                'last_used_at': '2026-12-01T10:00:00Z',
                'expires_at': '2026-12-31T08:00:00Z',
                'is_current': true,
              },
              {
                'id': 'sess-other',
                'client_app': 'field',
                'platform': 'ios',
                'device_id': 'dev-2',
                'device_name': 'iPad Air Site',
                'ip': '10.0.0.8',
                'created_at': '2026-11-29T08:00:00Z',
                'last_used_at': '2026-11-30T14:00:00Z',
                'expires_at': '2026-12-29T08:00:00Z',
                'is_current': false,
              },
            ],
          };
        }
        return {'data': {'status': 'ok'}};
      });
      final client = ApiClient(
        config: AppConfig(
          flavor: AppFlavor.admin,
          environment: AppEnvironment.dev,
          apiBaseUrl: Uri.parse('https://api.example.test'),
          useFakeApi: false,
          enableHttpLogs: false,
        ),
        authProvider: _FakeAuthProvider(),
        serverClock: ServerClock(),
        adapter: adapter,
      );
      final authRepo = AuthRepositoryImpl(AuthRemoteDataSource(client.raw));
      final memStore = _MemoryStore();
      final session = SessionService(
        secureStore: memStore,
        config: AppConfig(
          flavor: AppFlavor.admin,
          environment: AppEnvironment.dev,
          apiBaseUrl: Uri.parse('https://api.example.test'),
          useFakeApi: false,
          enableHttpLogs: false,
        ),
        logger: AppLogger(variant: 'adminDev'),
        dbManager: DatabaseManager(secureStore: memStore),
      );
      final ctrl = Get.put(ProfileController(authRepo, session));

      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProfilePage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pixel 9 Pro'), findsOneWidget);
      expect(find.text('This device'), findsOneWidget);
      expect(find.text('iPad Air Site'), findsOneWidget);
      expect(find.text('Revoke'), findsOneWidget);

      // Verify X-Organization-Id is omitted on /v1/me/sessions
      final listReq = adapter.requests.first;
      expect(listReq.headers.containsKey('X-Organization-Id'), isFalse);

      await tester.runAsync(() => ctrl.revokeSession('sess-other'));
      await tester.pump();
      final delReq = adapter.requests.firstWhere((r) => r.method == 'DELETE');
      expect(delReq.path, '/v1/me/sessions/sess-other');
      expect(delReq.headers['Idempotency-Key'], isNotEmpty);
      expect(delReq.headers.containsKey('X-Organization-Id'), isFalse);
    });

    testWidgets('M4-06: AdminOrgSettingsPage loads & updates organization defaults',
        (tester) async {
      final adapter = _StubAdapter((opts) {
        if (opts.path == '/v1/organization' && opts.method == 'GET') {
          return {
            'data': {
              'id': 'org-1',
              'name': 'Avenor Land',
              'slug': 'avenor-land',
              'status': 'active',
              'settings': {
                'default_sla_hours': {
                  'critical': 24,
                  'major': 72,
                  'minor': 168,
                  'cosmetic': 336,
                },
              },
            },
          };
        }
        if (opts.path == '/v1/organization' && opts.method == 'PATCH') {
          return {
            'data': {
              'id': 'org-1',
              'name': opts.data['name'],
              'slug': 'avenor-land',
              'status': 'active',
              'settings': opts.data['settings'],
            },
          };
        }
        return {'data': {}};
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      final memStore = _MemoryStore();
      final session = SessionService(
        secureStore: memStore,
        config: AppConfig(
          flavor: AppFlavor.admin,
          environment: AppEnvironment.dev,
          apiBaseUrl: Uri.parse('https://api.example.test'),
          useFakeApi: false,
          enableHttpLogs: false,
        ),
        logger: AppLogger(variant: 'adminDev'),
        dbManager: DatabaseManager(secureStore: memStore),
      );
      session.me.value = const MeData(
        user: AuthUser(
          id: 'u-1',
          email: 'oa@avenor.id',
          name: 'Org Admin',
          locale: 'en',
          status: 'active',
        ),
        organizations: [
          MeOrganization(
            id: 'org-1',
            name: 'Avenor Land',
            slug: 'avenor-land',
            orgRole: 'org_admin',
            permissions: ['member.manage'],
            projects: [],
          ),
        ],
      );
      session.activeOrgId.value = 'org-1';

      final ctrl = Get.put(
        AdminOrgSettingsController(
          MemberRepositoryImpl(dio),
          PermissionService(session),
        ),
      );

      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminOrgSettingsPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('avenor-land'), findsOneWidget);
      expect(find.text('Save settings'), findsOneWidget);

      ctrl.nameCtrl.text = 'Avenor Property Group';
      ctrl.criticalCtrl.text = '12';
      await tester.runAsync(() => ctrl.save());
      await tester.pump();

      final patchReq = adapter.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patchReq.data['name'], 'Avenor Property Group');
      expect(patchReq.data['settings']['default_sla_hours']['critical'], 12);
    });

    test('M4-07: TlsPinningPolicy verifies DER SHA-256 pins & DeviceIntegrityService reports non-blocking telemetry',
        () {
      final der = utf8.encode('sample-der-certificate-bytes');
      final fp = TlsPinningPolicy.fingerprintForDer(der);

      final openPolicy = TlsPinningPolicy.parse('');
      expect(openPolicy.isEnabled, isFalse);
      expect(openPolicy.verifyDer(der), isTrue);

      final strictPolicy = TlsPinningPolicy.parse('$fp, sha256/backupPin==');
      expect(strictPolicy.isEnabled, isTrue);
      expect(strictPolicy.verifyDer(der), isTrue);
      expect(strictPolicy.verifyDer(utf8.encode('other-cert')), isFalse);

      final crash = _RecordingCrashReporter();
      final integrity = DeviceIntegrityService(
        logger: AppLogger(variant: 'fieldProd'),
        crashReporter: crash,
        platformOverride: 'android',
        fileExists: (path) => path == '/sbin/.magisk',
      );
      expect(integrity.checkAndReport(), isTrue);
      expect(integrity.isCompromised, isTrue);
      expect(integrity.matchedIndicators, ['/sbin/.magisk']);
      expect(crash.errors.length, 1);
    });

    testWidgets('M4-07: SecureScreenGuard ref-counts FLAG_SECURE platform channel calls',
        (tester) async {
      final calls = <bool>[];
      const channel = MethodChannel(ScreenProtectionService.channelName);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'setSecure') {
          calls.add((call.arguments as Map)['enabled'] as bool);
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final service = ScreenProtectionService();
      final showSecond = ValueNotifier<bool>(true);

      await tester.pumpWidget(
        MaterialApp(
          home: SecureScreenGuard(
            service: service,
            child: ValueListenableBuilder<bool>(
              valueListenable: showSecond,
              builder: (_, visible, __) => visible
                  ? SecureScreenGuard(
                      service: service,
                      child: const Text('Nested'),
                    )
                  : const Text('Single'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(service.activeGuardCount, 2);
      expect(calls, [true]);

      showSecond.value = false;
      await tester.pump();
      expect(service.activeGuardCount, 1);
      expect(calls, [true]); // still protected while outer guard mounted

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump();
      expect(service.activeGuardCount, 0);
      expect(calls, [true, false]);
    });
  });
}
