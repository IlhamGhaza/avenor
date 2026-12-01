import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../domain/repositories/auth_repository.dart';

class ForgotResetPasswordController extends GetxController {
  ForgotResetPasswordController(this._authRepo, {String? initialToken})
      : isResetMode = (initialToken != null && initialToken.isNotEmpty).obs {
    if (initialToken != null) {
      tokenController.text = initialToken;
    }
  }

  final AuthRepository _authRepo;

  final emailController = TextEditingController();
  final tokenController = TextEditingController();
  final newPasswordController = TextEditingController();

  final RxBool isResetMode;
  final isSubmitting = false.obs;
  final linkSent = false.obs;
  final effects = UiEffectBus();

  void toggleMode() => isResetMode.toggle();

  Future<void> sendResetLink() async {
    if (isSubmitting.value) return;
    final email = emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) return;

    isSubmitting.value = true;
    final res = await _authRepo.forgotPassword(email);
    isSubmitting.value = false;

    switch (res) {
      case Ok():
        linkSent.value = true;
        isResetMode.value = true;
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> resetPassword() async {
    if (isSubmitting.value) return;
    final token = tokenController.text.trim();
    final password = newPasswordController.text;
    if (token.isEmpty || password.length < 10) return;

    isSubmitting.value = true;
    final res = await _authRepo.resetPassword(
      token: token,
      newPassword: password,
    );
    isSubmitting.value = false;

    switch (res) {
      case Ok():
        effects.emit(const NavigateTo('/sign-in'));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    tokenController.dispose();
    newPasswordController.dispose();
    effects.dispose();
    super.onClose();
  }
}
