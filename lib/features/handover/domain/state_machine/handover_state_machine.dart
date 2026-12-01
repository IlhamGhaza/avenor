import '../entities/handover_models.dart';

/// Transition specification mirrored from `WORKFLOW_STATE_MACHINES.md` §3
/// and `avenor-be/internal/handover/statemachine.go`.
final class HandoverTransitionSpec {
  const HandoverTransitionSpec({
    required this.to,
    required this.permission,
    this.ownerOnly = false,
    this.signatureRequired = false,
    this.docVersionRequired = false,
    this.reasonRequired = false,
    this.checkEligibility = false,
  });

  final HandoverStatus to;
  final String permission;
  final bool ownerOnly;
  final bool signatureRequired;
  final bool docVersionRequired;
  final bool reasonRequired;
  final bool checkEligibility;
}

/// Pure Dart handover workflow state machine.
abstract final class HandoverStateMachine {
  static const Map<HandoverStatus, Map<String, HandoverTransitionSpec>>
      _machine = {
    HandoverStatus.eligible: {
      HandoverAction.approveInspector: HandoverTransitionSpec(
        to: HandoverStatus.inspectorApproved,
        permission: 'handover.approve.inspector',
        signatureRequired: true,
        checkEligibility: true,
      ),
    },
    HandoverStatus.inspectorApproved: {
      HandoverAction.approvePm: HandoverTransitionSpec(
        to: HandoverStatus.pmApproved,
        permission: 'handover.approve.pm',
        checkEligibility: true,
      ),
    },
    HandoverStatus.ownerReview: {
      HandoverAction.accept: HandoverTransitionSpec(
        to: HandoverStatus.accepted,
        permission: 'handover.owner.decide',
        ownerOnly: true,
        signatureRequired: true,
        docVersionRequired: true,
        checkEligibility: true,
      ),
      HandoverAction.reject: HandoverTransitionSpec(
        to: HandoverStatus.ownerRejected,
        permission: 'handover.owner.decide',
        ownerOnly: true,
        reasonRequired: true,
      ),
    },
    HandoverStatus.ownerRejected: {
      HandoverAction.resume: HandoverTransitionSpec(
        to: HandoverStatus.preparing,
        permission: 'handover.prepare',
      ),
    },
  };

  static HandoverTransitionSpec? lookup(HandoverStatus status, String action) {
    return _machine[status]?[action];
  }

  /// Computes allowed actions for the current actor given permission check
  /// and unit ownership.
  static List<String> allowedActions({
    required Handover handover,
    required bool Function(String permission, String? projectId) canPermission,
    bool isUnitOwner = false,
  }) {
    final specs = _machine[handover.status];
    if (specs == null) return const [];

    final result = <String>[];
    for (final entry in specs.entries) {
      final spec = entry.value;
      if (!canPermission(spec.permission, handover.projectId)) continue;
      if (spec.ownerOnly && !isUnitOwner) continue;
      result.add(entry.key);
    }
    result.sort();
    return result;
  }

  static bool canEditChecklist(
    Handover handover, {
    required bool Function(String permission, String? projectId) canPermission,
  }) {
    if (!canPermission('handover.prepare', handover.projectId)) return false;
    return handover.status != HandoverStatus.accepted &&
        handover.status != HandoverStatus.completed;
  }

  static bool canInvalidateFrom(HandoverStatus status) {
    return status == HandoverStatus.eligible ||
        status == HandoverStatus.inspectorApproved ||
        status == HandoverStatus.pmApproved ||
        status == HandoverStatus.ownerReview;
  }
}
