import '../entities/defect_models.dart';

enum DefectAction {
  assign('assign'),
  startRepair('start_repair'),
  addProgress('add_progress'),
  submitRepair('submit_repair'),
  verify('verify'),
  reject('reject'),
  resumeRepair('resume_repair'),
  close('close'),
  reopen('reopen'),
  voidDefect('void');

  const DefectAction(this.wire);
  final String wire;
}

/// Pure Dart defect & repair state machine (`WORKFLOW_STATE_MACHINES.md` §2).
abstract final class DefectStateMachine {
  static List<DefectAction> allowedActions(
    Defect defect, {
    required bool canAssign,
    required bool canRepair,
    required bool canVerify,
    required bool canClose,
    required bool canReopen,
    required bool canVoid,
  }) {
    final actions = <DefectAction>[];
    switch (defect.status) {
      case 'reported':
        if (canAssign) actions.add(DefectAction.assign);
        if (canVoid) actions.add(DefectAction.voidDefect);
      case 'assigned':
        if (canRepair) actions.add(DefectAction.startRepair);
        if (canAssign) actions.add(DefectAction.assign);
        if (canVoid) actions.add(DefectAction.voidDefect);
      case 'in_progress':
        if (canRepair) {
          actions.add(DefectAction.addProgress);
          actions.add(DefectAction.submitRepair);
        }
        if (canAssign) actions.add(DefectAction.assign);
      case 'ready_for_verification':
        if (canVerify) {
          actions.add(DefectAction.verify);
          actions.add(DefectAction.reject);
        }
      case 'rejected':
        if (canRepair) actions.add(DefectAction.resumeRepair);
        if (canAssign) actions.add(DefectAction.assign);
      case 'verified':
        if (canClose) actions.add(DefectAction.close);
      case 'closed':
        if (canReopen) actions.add(DefectAction.reopen);
      case 'reopened':
        if (canAssign) actions.add(DefectAction.assign);
    }
    return actions;
  }
}
