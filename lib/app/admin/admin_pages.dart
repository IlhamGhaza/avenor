import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../core/security/permission_service.dart';
import '../../core/security/session_service.dart';
import '../../features/audit/data/repositories/audit_repository_impl.dart';
import '../../features/audit/domain/repositories/audit_repository.dart';
import '../../features/audit/presentation/admin/admin_audit_page.dart';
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
import '../../features/defects/presentation/admin/admin_defects_page.dart';
import '../../features/documents/data/repositories/document_repository_impl.dart';
import '../../features/documents/domain/repositories/document_repository.dart';
import '../../features/documents/presentation/shared/document_verify_page.dart';
import '../../features/documents/presentation/shared/document_viewer_page.dart';
import '../../features/documents/presentation/shared/documents_list_view.dart';
import '../../features/floor_plans/data/repositories/floor_plan_repository_impl.dart';
import '../../features/floor_plans/domain/repositories/floor_plan_repository.dart';
import '../../features/floor_plans/presentation/admin/admin_floor_plans_page.dart';
import '../../features/handover/data/repositories/handover_repository_impl.dart';
import '../../features/handover/domain/repositories/handover_repository.dart';
import '../../features/handover/presentation/admin/admin_handover_board_view.dart';
import '../../features/handover/presentation/admin/admin_handover_detail_page.dart';
import '../../features/inspections/data/repositories/inspection_repository_impl.dart';
import '../../features/inspections/domain/repositories/inspection_repository.dart';
import '../../features/inspections/presentation/admin/admin_work_page.dart';
import '../../features/members/data/repositories/member_repository_impl.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/members/presentation/admin/admin_members_page.dart';
import '../../features/members/presentation/admin/admin_org_settings_page.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/shared/inbox_page.dart';
import '../../features/projects/data/datasources/project_remote_data_source.dart';
import '../../features/projects/data/repositories/project_repository_impl.dart';
import '../../features/projects/domain/repositories/project_repository.dart';
import '../../features/projects/presentation/admin/admin_contractor_analytics_page.dart';
import '../../features/projects/presentation/admin/admin_overview_view.dart';
import '../../features/projects/presentation/admin/admin_projects_controllers.dart';
import '../../features/projects/presentation/admin/admin_projects_views.dart';
import '../../features/projects/presentation/admin/admin_unit_detail_page.dart';
import '../../features/projects/presentation/admin/admin_unit_qr_page.dart';
import '../../features/templates/data/repositories/template_repository_impl.dart';
import '../../features/templates/domain/repositories/template_repository.dart';
import '../../features/templates/presentation/admin/admin_templates_page.dart';
import '../middlewares/auth_middlewares.dart';
import '../shared_routes.dart';
import 'admin_routes.dart';
import 'shells/admin_shell_page.dart';

void _ensureAdminRepos() {
  final dio = Get.find<ApiClient>().raw;
  if (!Get.isRegistered<ProjectRepository>()) {
    Get.lazyPut<ProjectRepository>(
      () => ProjectRepositoryImpl(ProjectRemoteDataSource(dio)),
      fenix: true,
    );
  }
  if (!Get.isRegistered<MemberRepository>()) {
    Get.lazyPut<MemberRepository>(
      () => MemberRepositoryImpl(dio),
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
      () => InspectionRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<DefectRepository>()) {
    Get.lazyPut<DefectRepository>(
      () => DefectRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<FloorPlanRepository>()) {
    Get.lazyPut<FloorPlanRepository>(
      () => FloorPlanRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<NotificationRepository>()) {
    Get.lazyPut<NotificationRepository>(
      () => NotificationRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<HandoverRepository>()) {
    Get.lazyPut<HandoverRepository>(
      () => HandoverRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<DocumentRepository>()) {
    Get.lazyPut<DocumentRepository>(
      () => DocumentRepositoryImpl(dio),
      fenix: true,
    );
  }
  if (!Get.isRegistered<AuditRepository>()) {
    Get.lazyPut<AuditRepository>(
      () => AuditRepositoryImpl(dio),
      fenix: true,
    );
  }
}

/// Route table for AVENOR Admin (`NAVIGATION_SPECIFICATION.md` §4).
abstract final class AdminPages {
  static String resolveShell() => AdminRoutes.shell;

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
      name: AdminRoutes.shell,
      page: () => AdminShellPage(
        overviewBuilder: (_) => const AdminOverviewView(),
        projectsBuilder: (_) => const AdminProjectsView(),
        workBuilder: (_) => const AdminWorkView(),
        handoverBuilder: (_) => const AdminHandoverBoardView(),
      ),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminShellController());
        Get.lazyPut(() => AdminOverviewController(Get.find()));
        Get.lazyPut(() => AdminProjectsController(Get.find()));
        Get.lazyPut(() => AdminWorkController(Get.find(), Get.find()));
        Get.lazyPut(() => AdminHandoverBoardController(Get.find()));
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
      name: AdminRoutes.projectDetail,
      page: () => const AdminProjectTreePage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminProjectTreeController(Get.find(), Get.parameters['id']!),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('project.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.bulkUnits,
      page: () => const AdminBulkUnitsPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminBulkUnitsController(Get.find(), Get.parameters['id']!),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('property.manage')],
    ),
    GetPage<void>(
      name: AdminRoutes.unitDetail,
      page: () => const AdminUnitDetailPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminUnitDetailController(Get.find(), Get.parameters['unitId']!),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('unit.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.sla,
      page: () => const AdminSlaPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminSlaController(Get.find()));
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AdminRoutes.members,
      page: () => const AdminMembersPage(initialTab: 0),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminMembersController(Get.find()));
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AdminRoutes.contractors,
      page: () => const AdminMembersPage(initialTab: 1),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminMembersController(Get.find()));
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AdminRoutes.templates,
      page: () => const AdminTemplatesPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminTemplatesController(Get.find()));
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AdminRoutes.templateDetail,
      page: () => const AdminTemplateEditorPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminTemplateEditorController(Get.find(), Get.parameters['id']!),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('template.manage')],
    ),
    GetPage<void>(
      name: AdminRoutes.inspectionSchedule,
      page: () => const AdminScheduleInspectionsPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminScheduleInspectionsController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find(),
          ),
        );
      }),
      middlewares: [
        AuthMiddleware(),
        PermissionMiddleware('inspection.schedule'),
      ],
    ),
    GetPage<void>(
      name: AdminRoutes.inspectionReview,
      page: () => const AdminInspectionReviewPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminInspectionReviewController(
            Get.find(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('inspection.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.defects,
      page: () => const AdminDefectsPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminDefectsController(
            Get.find(),
            initialProjectId: Get.parameters['projectId'],
            initialSeverity: Get.parameters['severity'],
            initialStatus: Get.parameters['status'],
            initialAssigneeCompanyId: Get.parameters['assigneeCompanyId'],
            initialOverdue: Get.parameters['overdue'] == 'true',
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('defect.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.defectsAssign,
      page: () => const AdminBulkAssignPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        final ids = (Get.arguments as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        Get.lazyPut(
          () => AdminBulkAssignController(Get.find(), Get.find(), ids),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('defect.assign')],
    ),
    GetPage<void>(
      name: AdminRoutes.defectDetail,
      page: () => const AdminDefectDetailPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminDefectDetailController(
            Get.find(),
            Get.find<PermissionService>(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('defect.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.unitQr,
      page: () => const AdminUnitQrPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminUnitQrController(Get.find(), Get.parameters['unitId']!),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('property.manage')],
    ),
    GetPage<void>(
      name: AdminRoutes.floorPlans,
      page: () => const AdminFloorPlansPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminFloorPlansController(
            Get.find(),
            Get.parameters['projectId']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('project.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.inbox,
      page: () => Scaffold(
        appBar: AppBar(title: const Text('Inbox')),
        body: const InboxView(),
      ),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => InboxController(
            Get.find(),
            Get.find<SessionService>(),
            Get.find(),
          ),
        );
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage<void>(
      name: AdminRoutes.handoverDetail,
      page: () => const AdminHandoverDetailPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminHandoverDetailController(
            Get.find(),
            Get.find(),
            Get.find(),
            Get.find<PermissionService>(),
            Get.parameters['unitId']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('unit.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.documents,
      page: () => Scaffold(
        appBar: AppBar(title: const Text('Documents')),
        body: const DocumentsListView(
          viewerRoutePattern: AdminRoutes.documentViewer,
          verifyRoute: SharedRoutes.verifyDocumentLookup,
        ),
      ),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => DocumentsListController(
            Get.find(),
            Get.find<SessionService>(),
            Get.find<PermissionService>(),
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('document.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.documentViewer,
      page: () => const DocumentViewerPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => DocumentViewerController(
            Get.find(),
            Get.parameters['id']!,
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('document.view')],
    ),
    GetPage<void>(
      name: SharedRoutes.verifyDocument,
      page: () => const DocumentVerifyPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => DocumentVerifyController(
            Get.find(),
            initialToken: Get.parameters['qrToken'],
          ),
        );
      }),
    ),
    GetPage<void>(
      name: AdminRoutes.audit,
      page: () => const AdminAuditPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => AdminAuditController(Get.find(), Get.find()));
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('audit.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.contractorAnalytics,
      page: () => const AdminContractorAnalyticsPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        final pidArg = Get.arguments is String ? Get.arguments as String : null;
        Get.lazyPut(
          () => AdminContractorAnalyticsController(
            Get.find(),
            initialProjectId: pidArg ?? Get.parameters['projectId'],
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('analytics.view')],
    ),
    GetPage<void>(
      name: AdminRoutes.orgSettings,
      page: () => const AdminOrgSettingsPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(
          () => AdminOrgSettingsController(
            Get.find(),
            Get.find<PermissionService>(),
          ),
        );
      }),
      middlewares: [AuthMiddleware(), PermissionMiddleware('member.manage')],
    ),
    GetPage<void>(
      name: SharedRoutes.verifyDocumentLookup,
      page: () => const DocumentVerifyPage(),
      binding: BindingsBuilder(() {
        _ensureAdminRepos();
        Get.lazyPut(() => DocumentVerifyController(Get.find()));
      }),
    ),
  ];
}
