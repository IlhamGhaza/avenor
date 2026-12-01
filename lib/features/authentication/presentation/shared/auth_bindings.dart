import 'package:get/get.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import 'accept_invitation_controller.dart';
import 'choose_organization_page.dart';
import 'forgot_reset_password_controller.dart';
import 'profile_controller.dart';
import 'sign_in_controller.dart';
import 'splash_controller.dart';

AuthRepository ensureAuthRepository() {
  if (!Get.isRegistered<AuthRepository>()) {
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(AuthRemoteDataSource(Get.find<ApiClient>().raw)),
      fenix: true,
    );
  }
  return Get.find<AuthRepository>();
}

class SplashBinding extends Bindings {
  SplashBinding(this.resolveShellRoute);
  final String Function() resolveShellRoute;

  @override
  void dependencies() {
    final repo = ensureAuthRepository();
    Get.lazyPut(
      () => SplashController(
        authRepo: repo,
        session: Get.find<SessionService>(),
        permissions: Get.find<PermissionService>(),
        config: Get.find<AppConfig>(),
        resolveShellRoute: resolveShellRoute,
      ),
    );
  }
}

class SignInBinding extends Bindings {
  SignInBinding(this.resolveShellRoute);
  final String Function() resolveShellRoute;

  @override
  void dependencies() {
    final repo = ensureAuthRepository();
    Get.lazyPut(
      () => SignInController(
        authRepo: repo,
        session: Get.find<SessionService>(),
        permissions: Get.find<PermissionService>(),
        config: Get.find<AppConfig>(),
        resolveShellRoute: resolveShellRoute,
      ),
    );
  }
}

class ForgotResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    final repo = ensureAuthRepository();
    Get.lazyPut(
      () => ForgotResetPasswordController(
        repo,
        initialToken: Get.parameters['token'],
      ),
    );
  }
}

class AcceptInvitationBinding extends Bindings {
  AcceptInvitationBinding(this.resolveShellRoute);
  final String Function() resolveShellRoute;

  @override
  void dependencies() {
    final repo = ensureAuthRepository();
    Get.lazyPut(
      () => AcceptInvitationController(
        authRepo: repo,
        session: Get.find<SessionService>(),
        permissions: Get.find<PermissionService>(),
        config: Get.find<AppConfig>(),
        resolveShellRoute: resolveShellRoute,
        initialToken: Get.parameters['token'],
      ),
    );
  }
}

class ChooseOrganizationBinding extends Bindings {
  ChooseOrganizationBinding(this.resolveShellRoute);
  final String Function() resolveShellRoute;

  @override
  void dependencies() {
    Get.lazyPut(
      () => ChooseOrganizationController(
        session: Get.find<SessionService>(),
        permissions: Get.find<PermissionService>(),
        config: Get.find<AppConfig>(),
        resolveShellRoute: resolveShellRoute,
      ),
    );
  }
}

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    final repo = ensureAuthRepository();
    Get.lazyPut(
      () => ProfileController(repo, Get.find<SessionService>()),
    );
  }
}
