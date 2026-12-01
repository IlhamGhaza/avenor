import 'package:get/get.dart';

import '../../core/database/database_manager.dart';
import '../../core/network/api_client.dart';
import '../../core/security/permission_service.dart';
import '../../core/security/session_service.dart';
import '../../core/sync/sync_coordinator.dart';
import '../../features/authentication/presentation/shared/accept_invitation_page.dart';
import '../../features/authentication/presentation/shared/auth_bindings.dart';
import '../../features/authentication/presentation/shared/choose_organization_page.dart';
import '../../features/authentication/presentation/shared/forbidden_page.dart';
import '../../features/authentication/presentation/shared/forgot_reset_password_page.dart';
import '../../features/authentication/presentation/shared/more_controller.dart';
import '../../features/authentication/presentation/shared/profile_page.dart';
import '../../features/authentication/presentation/shared/sign_in_page.dart';
import '../../features/authentication/presentation/shared/splash_page.dart';
import '../../features/authentication/presentation/shared/wrong_app_page.dart';
import '../../features/defects/data/repositories/defect_repository_impl.dart';
import '../../features/defects/domain/repositories/defect_repository.dart';
import '../../features/defects/presentation/field/field_defects_verify_pages.dart';
import '../../features/evidence/data/repositories/evidence_repository_impl.dart';
import '../../features/evidence/domain/repositories/evidence_repository.dart';
import '../../features/inspections/data/repositories/inspection_repository_impl.dart';
import '../../features/inspections/domain/repositories/inspection_repository.dart';
import '../../features/inspections/presentation/field/field_inspection_flow_pages.dart';
import '../../features/inspections/presentation/field/field_today_units_pages.dart';
import '../../features/projects/data/datasources/project_remote_data_source.dart';
import '../../features/projects/data/repositories/project_repository_impl.dart';
import '../../features/projects/domain/repositories/project_repository.dart';
import '../../features/projects/presentation/field/field_owner_pages.dart';
import '../../features/repairs/presentation/field/field_repairs_pages.dart';
import '../../features/sync_center/presentation/field/sync_center_page.dart';
import '../../features/templates/data/repositories/template_repository_impl.dart';
import '../../features/templates/domain/repositories/template_repository.dart';
import '../middlewares/auth_middlewares.dart';
import '../shared_routes.dart';
import 'field_routes.dart';
import 'shells/field_shell_page.dart';

void _ensureFieldRepos() {
  final dio = Get.find<ApiClient>().raw;
  final dbMgr = Get.find<DatabaseManager>();
  final sync = Get.find<SyncCoordinator>();
  if (!Get.isRegistered<ProjectRepository>()) {
    Get.lazyPut<ProjectRepository>(
      () => ProjectRepositoryImpl(ProjectRemoteDataSource(dio)),
      fenix: true,
    );
  }
  if (!Get.isRegistered<TemplateRepository>()) {
    Get.lazyPut<TemplateRepository>(
      () => TemplateRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<InspectionRepository>()) {
    Get.lazyPut<InspectionRepository>(
      () => InspectionRepositoryImpl(
        dio,
        dbProvider: () => dbMgr.isOpen ? dbMgr.db : null,
        onLocalWrite: sync.nudge,
      ),
      fenix: true,
    );
  }
  if (!Get.isRegistered<DefectRepository>()) {
    Get.lazyPut<DefectRepository>(
      () => DefectRepositoryImpl(
        dio,
        dbProvider: () => dbMgr.isOpen ? dbMgr.db : null,
        onLocalWrite: sync.nudge,
      ),
      fenix: true,
    );
  }
  if (!Get.isRegistered<EvidenceRepository>()) {
    Get.lazyPut<EvidenceRepository>(
      () => EvidenceRepositoryImpl(
        dio,
        dbProvider: () => dbMgr.isOpen ? dbMgr.db : null,
        onLocalWrite: sync.nudge,
      ),
      fenix: true,
    );
  }
}

/// Route table for AVENOR Field (`NAVIGATION_SPECIFICATION.md` §3).
abstract final class FieldPages {
  static String resolveShell() => FieldRoutes.shell;

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: SharedRoutes.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(resolveShell),
    ),
    GetPage<void>(
      name: SharedRoutes.signIn,
      page: () => const SignInPage(),
      binding: SignInBinding(resolveShell),
    ),
    GetPage<void>(
      name: SharedRoutes.forgotPassword,
      page: () => const ForgotResetPasswordPage(),
      binding: ForgotResetPasswordBinding(),
    ),
    GetPage<void>(
      name: SharedRoutes.resetPassword,
      page: () => const ForgotResetPasswordPage(),
      binding: ForgotResetPasswordBinding(),
    ),
    GetPage<void>(
      name: SharedRoutes.acceptInvitation,
      page: () => const AcceptInvitationPage(),
      binding: AcceptInvitationBinding(resolveShell),
    ),
    GetPage<void>(
      name: SharedRoutes.organizations,
      page: () => const ChooseOrganizationPage(),
      binding: ChooseOrganizationBinding(resolveShell),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: SharedRoutes.wrongApp,
      page: () => const WrongAppPage(),
    ),
    GetPage<void>(
      name: SharedRoutes.forbidden,
      page: () => const ForbiddenPage(),
    ),
    GetPage<void>(
      name: SharedRoutes.profile,
      page: () => const ProfilePage(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.shell,
      page: () => FieldShellPage(
        inspectorTodayBuilder: (_) => const FieldTodayView(),
        inspectorUnitsBuilder: (_) => const FieldUnitsView(),
        inspectorVerifyBuilder: (_) => const FieldVerifyQueueView(),
        contractorTasksBuilder: (_) => const FieldRepairTasksView(),
        ownerMyUnitBuilder: (_) => const FieldOwnerMyUnitView(),
        ownerDefectsBuilder: (_) => const FieldOwnerDefectsView(),
      ),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(() => FieldShellController(Get.find<PermissionService>()));
        Get.lazyPut(() => FieldTodayController(Get.find(), Get.find()));
        Get.lazyPut(
          () => FieldUnitsController(Get.find(), Get.find(), Get.find()),
        );
        Get.lazyPut(() => FieldVerifyQueueController(Get.find()));
        Get.lazyPut(() => FieldRepairTasksController(Get.find()));
        Get.lazyPut(
          () => FieldOwnerController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
          ),
        );
        Get.lazyPut(
          () => MoreController(
            session: Get.find(),
            permissions: Get.find(),
            preferences: Get.find(),
            config: Get.find(),
            dbManager: Get.find(),
          ),
        );
      }),
      middlewares: [
        AuthMiddleware(),
        AppCompatibilityMiddleware(),
        OrgContextMiddleware(),
      ],
    ),
    GetPage<void>(
      name: FieldRoutes.unitDetail,
      page: () => const FieldUnitDetailPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(
          () => FieldUnitDetailController(
            Get.find(),
            Get.parameters['unitId']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.inspectionOverview,
      page: () => const FieldInspectionOverviewPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(
          () => FieldInspectionController(
            Get.find(),
            Get.find(),
            Get.find<SessionService>(),
            Get.find<PermissionService>(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.inspectionChecklist,
      page: () => const FieldChecklistPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        if (!Get.isRegistered<FieldInspectionController>()) {
          Get.lazyPut(
            () => FieldInspectionController(
              Get.find(),
              Get.find(),
              Get.find<SessionService>(),
              Get.find<PermissionService>(),
              Get.parameters['id']!,
            ),
          );
        }
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.inspectionReview,
      page: () => const FieldInspectionReviewPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        if (!Get.isRegistered<FieldInspectionController>()) {
          Get.lazyPut(
            () => FieldInspectionController(
              Get.find(),
              Get.find(),
              Get.find<SessionService>(),
              Get.find<PermissionService>(),
              Get.parameters['id']!,
            ),
          );
        }
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.defectNew,
      page: () => const FieldReportDefectPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        final args = Get.arguments as Map<String, dynamic>?;
        Get.lazyPut(
          () => FieldReportDefectController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find<SessionService>(),
            inspectionId: Get.parameters['inspectionId'] ?? '',
            itemId: Get.parameters['itemId'],
            roomId: Get.parameters['roomId'],
            initialTitle: args?['title'] as String?,
            initialCategory: args?['category'] as String?,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('defect.report')],
    ),
    GetPage<void>(
      name: FieldRoutes.defectDetail,
      page: () => const FieldDefectDetailPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(
          () => FieldDefectDetailController(
            Get.find(),
            Get.find(),
            Get.find<PermissionService>(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: FieldRoutes.defectCompare,
      page: () => const FieldVerifyComparePage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(
          () => FieldVerifyCompareController(
            Get.find(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('repair.verify')],
    ),
    GetPage<void>(
      name: FieldRoutes.repairTask,
      page: () => const FieldRepairTaskPage(),
      binding: BindingsBuilder(() {
        _ensureFieldRepos();
        Get.lazyPut(
          () => FieldRepairTaskController(
            Get.find(),
            Get.find(),
            Get.find<SessionService>(),
            Get.parameters['defectId']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('repair.update')],
    ),
    GetPage<void>(
      name: FieldRoutes.syncCenter,
      page: () => const SyncCenterPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SyncCenterController(Get.find(), Get.find()));
      }),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
