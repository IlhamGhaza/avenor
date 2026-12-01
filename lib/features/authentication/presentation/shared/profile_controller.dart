import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/session_service.dart';
import '../../domain/entities/auth_models.dart';
import '../../domain/repositories/auth_repository.dart';

class ProfileController extends GetxController {
  ProfileController(this._authRepo, this._session);

  final AuthRepository _authRepo;
  final SessionService _session;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  final isSavingProfile = false.obs;
  final isChangingPassword = false.obs;
  final sessionsState = Rx<ViewState<List<UserSession>>>(const Loading());
  final revokingSessionId = RxnString();
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    final user = _session.me.value?.user;
    if (user != null) {
      nameController.text = user.name;
      phoneController.text = user.phone ?? '';
    }
    loadSessions();
  }

  Future<void> loadSessions() async {
    sessionsState.value = const Loading();
    final res = await _authRepo.listSessions();
    sessionsState.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> revokeSession(String sessionId) async {
    if (revokingSessionId.value != null) return;
    revokingSessionId.value = sessionId;
    final res = await _authRepo.revokeSession(sessionId);
    revokingSessionId.value = null;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await loadSessions();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> saveProfile() async {
    if (isSavingProfile.value) return;
    isSavingProfile.value = true;
    final res = await _authRepo.updateMe(
      name: nameController.text.trim(),
      phone: phoneController.text.trim().isEmpty
          ? null
          : phoneController.text.trim(),
    );
    isSavingProfile.value = false;

    switch (res) {
      case Ok(:final value):
        final current = _session.me.value;
        if (current != null) {
          await _session.saveMe(current.copyWithUser(value));
        }
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> changePassword() async {
    if (isChangingPassword.value) return;
    final cur = currentPasswordController.text;
    final next = newPasswordController.text;
    if (cur.isEmpty || next.length < 10) return;

    isChangingPassword.value = true;
    final res = await _authRepo.changePassword(
      currentPassword: cur,
      newPassword: next,
    );
    isChangingPassword.value = false;

    switch (res) {
      case Ok():
        currentPasswordController.clear();
        newPasswordController.clear();
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await loadSessions();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    effects.dispose();
    super.onClose();
  }
}
