import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../domain/repositories/auth_repository.dart';

class SignInController extends GetxController {
  SignInController({
    required AuthRepository authRepo,
    required SessionService session,
    required PermissionService permissions,
    required AppConfig config,
    required String Function() resolveShellRoute,
  })  : _authRepo = authRepo,
        _session = session,
        _permissions = permissions,
        _config = config,
        _resolveShellRoute = resolveShellRoute;

  final AuthRepository _authRepo;
  final SessionService _session;
  final PermissionService _permissions;
  final AppConfig _config;
  final String Function() _resolveShellRoute;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final isSubmitting = false.obs;
  final emailError = RxnString();
  final passwordError = RxnString();
  final formError = RxnString();
  final effects = UiEffectBus();

  void toggleObscure() => obscurePassword.toggle();

  Future<void> signIn() async {
    if (isSubmitting.value) return;
    emailError.value = null;
    passwordError.value = null;
    formError.value = null;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      emailError.value = 'Enter a valid email address';
      return;
    }
    if (password.isEmpty) {
      passwordError.value = 'Enter your password';
      return;
    }

    isSubmitting.value = true;
    final device = await _session.buildDevicePayload();
    final loginRes = await _authRepo.login(
      email: email,
      password: password,
      device: device,
    );

    switch (loginRes) {
      case Err(:final failure):
        isSubmitting.value = false;
        _applyFailure(failure);
        return;
      case Ok(:final value):
        await _session.saveTokens(value);
    }

    final meRes = await _authRepo.getMe();
    isSubmitting.value = false;

    switch (meRes) {
      case Err(:final failure):
        await _session.clearSession();
        _applyFailure(failure);
        return;
      case Ok(:final value):
        await _session.saveMe(value);
    }

    if (!_permissions.isCompatibleWithFlavor(_config.flavor)) {
      effects.emit(const NavigateTo(SharedRoutes.wrongApp));
      return;
    }

    final orgs = _session.me.value?.organizations ?? const [];
    if (orgs.length > 1 && _session.activeOrgId.value == null) {
      effects.emit(const NavigateTo(SharedRoutes.organizations));
      return;
    }

    await _session.ensureDbOpen();
    final redirect = Get.parameters['redirect'];
    final target = (redirect != null && redirect.isNotEmpty)
        ? redirect
        : _resolveShellRoute();
    effects.emit(NavigateTo(target));
  }

  void _applyFailure(AppFailure failure) {
    switch (failure) {
      case UnauthenticatedFailure():
        formError.value = 'Incorrect email or password.';
      case ValidationFailure(:final fieldErrors, :final message):
        emailError.value = fieldErrors['email'];
        passwordError.value = fieldErrors['password'];
        formError.value = message ?? 'Check the highlighted fields.';
      default:
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    effects.dispose();
    super.onClose();
  }
}
