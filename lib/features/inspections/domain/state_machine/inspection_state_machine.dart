import '../entities/inspection_models.dart';

enum InspectionAction {
  start('start'),
  submit('submit'),
  approve('approve'),
  returnForRevision('return'),
  resume('resume'),
  cancel('cancel');

  const InspectionAction(this.wire);
  final String wire;
}

/// Pure Dart inspection state machine (`WORKFLOW_STATE_MACHINES.md` §1).
abstract final class InspectionStateMachine {
  static List<InspectionAction> allowedActions(
    Inspection inspection, {
    required bool canPerform,
    required bool canReview,
    required bool canSchedule,
  }) {
    final actions = <InspectionAction>[];
    switch (inspection.status) {
      case 'scheduled':
        if (canPerform) actions.add(InspectionAction.start);
        if (canSchedule) actions.add(InspectionAction.cancel);
      case 'in_progress':
        if (canPerform) actions.add(InspectionAction.submit);
        if (canSchedule) actions.add(InspectionAction.cancel);
      case 'submitted':
        if (canReview) {
          actions.add(InspectionAction.approve);
          actions.add(InspectionAction.returnForRevision);
        }
      case 'returned':
        if (canPerform) actions.add(InspectionAction.resume);
    }
    return actions;
  }
}
