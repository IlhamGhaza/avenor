import 'dart:async';

import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/domain/ui_effect.dart';
import 'package:avenor/features/authentication/domain/entities/auth_models.dart';
import 'package:avenor/features/defects/domain/entities/defect_models.dart';
import 'package:avenor/features/defects/domain/state_machine/defect_state_machine.dart';
import 'package:avenor/features/evidence/domain/entities/evidence_models.dart';
import 'package:avenor/features/floor_plans/domain/entities/floor_plan_models.dart';
import 'package:avenor/features/handover/domain/entities/handover_models.dart';
import 'package:avenor/features/handover/domain/state_machine/handover_state_machine.dart';
import 'package:avenor/features/inspections/domain/entities/inspection_models.dart';
import 'package:avenor/features/inspections/domain/state_machine/inspection_state_machine.dart';
import 'package:avenor/features/members/domain/entities/member_models.dart';
import 'package:avenor/features/projects/domain/entities/project_models.dart';
import 'package:avenor/features/templates/domain/entities/template_models.dart';
import 'package:flutter_test/flutter_test.dart';

Defect _defect(String status) => Defect(
      id: 'd-1',
      projectId: 'p-1',
      unitId: 'u-1',
      title: 'Retak rambut keramik dinding',
      category: 'finishing',
      severity: 'major',
      status: status,
    );

Inspection _inspection(String status) => Inspection(
      id: 'i-1',
      projectId: 'p-1',
      unitId: 'u-1',
      templateVersionId: 'tv-1',
      status: status,
    );

Handover _handover(HandoverStatus status) => Handover(
      id: 'h-1',
      projectId: 'p-1',
      unitId: 'u-1',
      openedBy: 'u-pm',
      status: status,
      eligibility: const HandoverEligibility(passed: true),
    );

void main() {
  group('Core domain primitives', () {
    test('Result.fold dispatches Ok and Err cleanly', () {
      const Result<int> ok = Ok(42);
      const Result<int> err = Err(NetworkFailure());

      expect(ok.fold(ok: (v) => v * 2, err: (_) => -1), 84);
      expect(err.fold(ok: (v) => v * 2, err: (f) => f is NetworkFailure ? -1 : 0), -1);
    });

    test('UiEffectBus emits and ignores emit after dispose', () async {
      final bus = UiEffectBus();
      final seen = <UiEffect>[];
      final sub = bus.stream.listen(seen.add);

      final completer = Completer<bool>();
      bus.emit(const ShowMessage(MessageKey.savedOnPhone));
      bus.emit(const ShowFailure(NetworkFailure()));
      bus.emit(const NavigateTo('/units', args: 'u-1'));
      bus.emit(
        ConfirmRequest(
          title: 'Discard',
          body: 'Pending changes will be lost.',
          confirmLabel: 'Discard',
          completer: completer,
          isDestructive: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(seen.length, 4);
      expect((seen[2] as NavigateTo).route, '/units');
      expect((seen[3] as ConfirmRequest).isDestructive, isTrue);

      await sub.cancel();
      await bus.dispose();
      // Must not throw after dispose.
      bus.emit(const ShowMessage(MessageKey.actionFailed));
    });
  });

  group('DefectStateMachine — exhaustive mutation matrix', () {
    test('every status × full permissions produces exact allowed actions', () {
      List<DefectAction> allFor(String status) => DefectStateMachine.allowedActions(
            _defect(status),
            canAssign: true,
            canRepair: true,
            canVerify: true,
            canClose: true,
            canReopen: true,
            canVoid: true,
          );

      expect(allFor('reported'), [DefectAction.assign, DefectAction.voidDefect]);
      expect(
        allFor('assigned'),
        [DefectAction.startRepair, DefectAction.assign, DefectAction.voidDefect],
      );
      expect(
        allFor('in_progress'),
        [DefectAction.addProgress, DefectAction.submitRepair, DefectAction.assign],
      );
      expect(
        allFor('ready_for_verification'),
        [DefectAction.verify, DefectAction.reject],
      );
      expect(allFor('rejected'), [DefectAction.resumeRepair, DefectAction.assign]);
      expect(allFor('verified'), [DefectAction.close]);
      expect(allFor('closed'), [DefectAction.reopen]);
      expect(allFor('reopened'), [DefectAction.assign]);
      expect(allFor('voided'), isEmpty);
      expect(allFor('unknown_status'), isEmpty);
    });

    test('zero permissions yields empty actions for every status', () {
      for (final status in const [
        'reported',
        'assigned',
        'in_progress',
        'ready_for_verification',
        'rejected',
        'verified',
        'closed',
        'reopened',
        'voided',
      ]) {
        expect(
          DefectStateMachine.allowedActions(
            _defect(status),
            canAssign: false,
            canRepair: false,
            canVerify: false,
            canClose: false,
            canReopen: false,
            canVoid: false,
          ),
          isEmpty,
          reason: 'Status $status must deny all actions without permissions',
        );
      }
    });

    test('contractor cannot verify, close, reopen, or void', () {
      for (final status in const [
        'reported',
        'ready_for_verification',
        'verified',
        'closed',
      ]) {
        final actions = DefectStateMachine.allowedActions(
          _defect(status),
          canAssign: false,
          canRepair: true,
          canVerify: false,
          canClose: false,
          canReopen: false,
          canVoid: false,
        );
        expect(actions, isEmpty);
      }
    });
  });

  group('InspectionStateMachine — exhaustive mutation matrix', () {
    test('every status × full permissions produces exact allowed actions', () {
      List<InspectionAction> allFor(String status) =>
          InspectionStateMachine.allowedActions(
            _inspection(status),
            canPerform: true,
            canReview: true,
            canSchedule: true,
          );

      expect(allFor('scheduled'), [InspectionAction.start, InspectionAction.cancel]);
      expect(allFor('in_progress'), [InspectionAction.submit, InspectionAction.cancel]);
      expect(
        allFor('submitted'),
        [InspectionAction.approve, InspectionAction.returnForRevision],
      );
      expect(allFor('returned'), [InspectionAction.resume]);
      expect(allFor('approved'), isEmpty);
      expect(allFor('cancelled'), isEmpty);
    });

    test('zero permissions denies every inspection transition', () {
      for (final status in const ['scheduled', 'in_progress', 'submitted', 'returned']) {
        expect(
          InspectionStateMachine.allowedActions(
            _inspection(status),
            canPerform: false,
            canReview: false,
            canSchedule: false,
          ),
          isEmpty,
        );
      }
    });
  });

  group('HandoverStateMachine — exhaustive mutation matrix', () {
    test('lookup, allowedActions, ownerOnly gate, canEditChecklist, canInvalidateFrom', () {
      expect(
        HandoverStateMachine.lookup(
          HandoverStatus.eligible,
          HandoverAction.approveInspector,
        )?.signatureRequired,
        isTrue,
      );
      expect(
        HandoverStateMachine.lookup(HandoverStatus.completed, HandoverAction.accept),
        isNull,
      );

      bool allowAll(String _, String? _) => true;
      bool denyAll(String _, String? _) => false;

      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.eligible),
          canPermission: allowAll,
        ),
        [HandoverAction.approveInspector],
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.inspectorApproved),
          canPermission: allowAll,
        ),
        [HandoverAction.approvePm],
      );
      // Owner-only gate blocks non-owner even if permission function returns true.
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.ownerReview),
          canPermission: allowAll,
          isUnitOwner: false,
        ),
        isEmpty,
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.ownerReview),
          canPermission: allowAll,
          isUnitOwner: true,
        ),
        [HandoverAction.accept, HandoverAction.reject],
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.ownerRejected),
          canPermission: allowAll,
        ),
        [HandoverAction.resume],
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.completed),
          canPermission: allowAll,
        ),
        isEmpty,
      );
      expect(
        HandoverStateMachine.allowedActions(
          handover: _handover(HandoverStatus.eligible),
          canPermission: denyAll,
        ),
        isEmpty,
      );

      expect(
        HandoverStateMachine.canEditChecklist(
          _handover(HandoverStatus.preparing),
          canPermission: allowAll,
        ),
        isTrue,
      );
      expect(
        HandoverStateMachine.canEditChecklist(
          _handover(HandoverStatus.accepted),
          canPermission: allowAll,
        ),
        isFalse,
      );
      expect(
        HandoverStateMachine.canEditChecklist(
          _handover(HandoverStatus.completed),
          canPermission: allowAll,
        ),
        isFalse,
      );
      expect(
        HandoverStateMachine.canEditChecklist(
          _handover(HandoverStatus.preparing),
          canPermission: denyAll,
        ),
        isFalse,
      );

      expect(HandoverStateMachine.canInvalidateFrom(HandoverStatus.eligible), isTrue);
      expect(
        HandoverStateMachine.canInvalidateFrom(HandoverStatus.inspectorApproved),
        isTrue,
      );
      expect(HandoverStateMachine.canInvalidateFrom(HandoverStatus.pmApproved), isTrue);
      expect(HandoverStateMachine.canInvalidateFrom(HandoverStatus.ownerReview), isTrue);
      expect(HandoverStateMachine.canInvalidateFrom(HandoverStatus.preparing), isFalse);
      expect(HandoverStateMachine.canInvalidateFrom(HandoverStatus.completed), isFalse);
    });
  });

  group('Template models & TemplateConditionEvaluator', () {
    test('round-trips JSON for ItemCondition, TemplateItem, TemplateCategory, InspectionTemplate, TemplateVersion', () {
      const cond = ItemCondition(
        dependsOnItemId: 'item-1',
        operator: 'in',
        expectedValue: ['fail', 'na'],
      );
      final cond2 = ItemCondition.fromJson(cond.toJson());
      expect(cond2.dependsOnItemId, 'item-1');
      expect(cond2.operator, 'in');

      final item = TemplateItem(
        id: 'item-2',
        label: 'Foto detail retakan',
        itemType: 'choice',
        required: true,
        photoRequired: true,
        defaultDefectCategory: 'wall',
        helpText: 'Ambil dari jarak 1 meter',
        options: const ['Ringan', 'Sedang'],
        condition: cond,
      );
      final item2 = TemplateItem.fromJson(item.toJson());
      expect(item2.label, 'Foto detail retakan');
      expect(item2.photoRequired, isTrue);
      expect(item2.options, ['Ringan', 'Sedang']);
      expect(item2.condition?.dependsOnItemId, 'item-1');

      final cat = TemplateCategory(id: 'c-1', name: 'Dinding', items: [item]);
      final cat2 = TemplateCategory.fromJson(cat.toJson());
      expect(cat2.items.single.id, 'item-2');

      final tpl = InspectionTemplate.fromJson({
        'id': 'tpl-1',
        'name': 'Serah Terima Apartemen',
        'project_id': 'p-1',
        'version': 2,
        'latest_version_id': 'tv-2',
        'latest_version_number': 2,
        'draft': {
          'categories': [cat.toJson()],
        },
      });
      expect(tpl.categories.length, 1);
      expect(tpl.latestVersionNumber, 2);

      final tv = TemplateVersion.fromJson({
        'id': 'tv-2',
        'template_id': 'tpl-1',
        'name': 'Serah Terima v2',
        'version_number': 2,
        'tree': {
          'categories': [cat.toJson()],
        },
      });
      expect(tv.categories.single.name, 'Dinding');
    });

    test('evaluates equals, not_equals, in, unknown operator, and cycle/missing ref detection', () {
      const eqItem = TemplateItem(
        id: 'a',
        label: 'A',
        condition: ItemCondition(
          dependsOnItemId: 'root',
          operator: 'equals',
          expectedValue: 'fail',
        ),
      );
      const neqItem = TemplateItem(
        id: 'b',
        label: 'B',
        condition: ItemCondition(
          dependsOnItemId: 'root',
          operator: 'not_equals',
          expectedValue: 'pass',
        ),
      );
      const inItem = TemplateItem(
        id: 'c',
        label: 'C',
        condition: ItemCondition(
          dependsOnItemId: 'root',
          operator: 'in',
          expectedValue: ['fail', 'na'],
        ),
      );
      const unknownOp = TemplateItem(
        id: 'd',
        label: 'D',
        condition: ItemCondition(
          dependsOnItemId: 'root',
          operator: 'custom',
          expectedValue: 'x',
        ),
      );

      expect(TemplateConditionEvaluator.isVisible(eqItem, {'root': 'fail'}), isTrue);
      expect(TemplateConditionEvaluator.isVisible(eqItem, {'root': 'pass'}), isFalse);
      expect(TemplateConditionEvaluator.isVisible(neqItem, {}), isFalse);
      expect(TemplateConditionEvaluator.isVisible(neqItem, {'root': 'fail'}), isTrue);
      expect(TemplateConditionEvaluator.isVisible(inItem, {'root': 'na'}), isTrue);
      expect(TemplateConditionEvaluator.isVisible(inItem, {'root': 'pass'}), isFalse);
      expect(TemplateConditionEvaluator.isVisible(unknownOp, {}), isTrue);

      // Missing reference detected
      expect(
        TemplateConditionEvaluator.hasCycleOrInvalidRef([
          const TemplateCategory(id: 'c1', name: 'C', items: [eqItem]),
        ]),
        isTrue,
      );

      // Cycle A -> B -> A detected
      expect(
        TemplateConditionEvaluator.hasCycleOrInvalidRef([
          const TemplateCategory(
            id: 'c1',
            name: 'C',
            items: [
              TemplateItem(
                id: 'a',
                label: 'A',
                condition: ItemCondition(
                  dependsOnItemId: 'b',
                  operator: 'equals',
                  expectedValue: 'fail',
                ),
              ),
              TemplateItem(
                id: 'b',
                label: 'B',
                condition: ItemCondition(
                  dependsOnItemId: 'a',
                  operator: 'equals',
                  expectedValue: 'fail',
                ),
              ),
            ],
          ),
        ]),
        isTrue,
      );
    });
  });

  group('Domain entities JSON round-trips', () {
    test('FloorPlanItem & DefectMarker parse urls and fallback fields', () {
      final fp = FloorPlanItem.fromJson({
        'id': 'fp-1',
        'project_id': 'p-1',
        'name': 'Tipe 2BR - Lantai 12',
        'unit_type_id': 'ut-1',
        'floor_id': 'fl-12',
        'urls': {
          'thumb': 'https://cdn.avenor.id/fp-thumb.png',
          'display': 'https://cdn.avenor.id/fp-display.png',
        },
      });
      expect(fp.thumbUrl, 'https://cdn.avenor.id/fp-thumb.png');
      expect(fp.displayUrl, 'https://cdn.avenor.id/fp-display.png');

      const marker = DefectMarker(
        defectId: 'd-1',
        floorPlanId: 'fp-1',
        x: 0.42,
        y: 0.78,
        defectCode: 'DEF-0012',
        defectTitle: 'Nat keramik retak',
        severity: 'critical',
      );
      expect(marker.x, 0.42);
      expect(marker.severity, 'critical');
    });

    test('Member & ContractorCompany models parse JSON', () {
      final m = OrgMember.fromJson({
        'user_id': 'u-1',
        'email': 'budi@avenor.id',
        'name': 'Budi Santoso',
        'org_role': 'member',
        'status': 'active',
      });
      expect(m.name, 'Budi Santoso');
      expect(m.orgRole, 'member');

      final c = ContractorCompany.fromJson({
        'id': 'cc-1',
        'name': 'PT Karya Mandiri',
        'contact_email': 'ops@karyamandiri.id',
        'contact_phone': '+62215551234',
      });
      expect(c.name, 'PT Karya Mandiri');
      expect(c.contactEmail, 'ops@karyamandiri.id');

      final pm = ProjectMember.fromJson({
        'id': 'pm-1',
        'project_id': 'p-1',
        'project_role': 'inspector',
        'user_id': 'u-1',
        'user_name': 'Budi Santoso',
      });
      expect(pm.displayName, 'Budi Santoso');
    });

    test('EvidenceItem & AnnotationShape round-trip JSON', () {
      const shape = AnnotationShape(
        type: 'arrow',
        colorKey: 'danger',
        from: [0.1, 0.2],
        to: [0.5, 0.6],
        points: [
          [0.1, 0.2],
          [0.5, 0.6],
        ],
        at: [0.3, 0.4],
        text: 'Retak 30cm',
      );
      final parsedShape = AnnotationShape.fromJson(
        Map<String, dynamic>.from(shape.toJson()),
      );
      expect(parsedShape.type, 'arrow');
      expect(parsedShape.points.length, 2);
      expect(parsedShape.text, 'Retak 30cm');

      final ev = EvidenceItem.fromJson({
        'id': 'ev-1',
        'project_id': 'p-1',
        'defect_id': 'd-1',
        'kind': 'before',
        'urls': {'thumb': '/t.jpg', 'display': '/d.jpg'},
        'sha256': 'abc123',
        'device_captured_at': '2026-12-01T09:00:00Z',
        'server_received_at': '2026-12-01T09:01:00Z',
        'gps_lat': -6.2088,
        'gps_lng': 106.8456,
        'gps_accuracy_meters': 4.5,
        'device_model': 'Pixel 8',
        'annotations': [shape.toJson()],
        'annotations_version': 2,
      });
      expect(ev.kind, 'before');
      expect(ev.annotations.length, 1);
      expect(ev.gpsLat, -6.2088);
    });

    test('Auth models (AuthUser, MeData, DevicePayload, UserSession) parse & copyWith', () {
      final me = MeData.fromJson({
        'user': {
          'id': 'u-1',
          'email': 'sari@avenor.id',
          'name': 'Sari Wijaya',
          'phone': '+628123456',
          'locale': 'id',
          'status': 'active',
        },
        'organizations': [
          {
            'id': 'org-1',
            'name': 'PT Graha Utama',
            'org_roles': ['org_admin'],
            'permissions': ['member.manage', 'project.manage'],
            'projects': [
              {
                'project_id': 'p-1',
                'project_code': 'MM-01',
                'project_name': 'Menara Menteng',
                'roles': ['project_manager'],
                'permissions': ['defect.assign'],
              },
            ],
          },
        ],
      });
      expect(me.user.name, 'Sari Wijaya');
      expect(me.toJson()['organizations'], isA<List<dynamic>>());
      final updated = me.copyWithUser(
        AuthUser(
          id: me.user.id,
          email: me.user.email,
          name: 'Sari W.',
          phone: me.user.phone,
          locale: me.user.locale,
          status: me.user.status,
        ),
      );
      expect(updated.user.name, 'Sari W.');

      const device = DevicePayload(
        deviceId: 'dev-1',
        platform: 'android',
        clientApp: 'field',
        appVersion: '1.0.0+1',
        deviceName: 'Pixel 8',
      );
      expect(device.toJson()['platform'], 'android');

      final session = UserSession.fromJson({
        'id': 'sess-1',
        'device_name': 'Pixel 8 Pro',
        'client_app': 'field',
        'app_version': '1.0.0+1',
        'last_used_at': '2026-12-01T10:00:00Z',
        'is_current': true,
      });
      expect(session.isCurrent, isTrue);
      expect(session.deviceName, 'Pixel 8 Pro');
    });

    test('Project models (Project, ProjectSettings, SlaPolicy, BulkUnitItemResult, AnalyticsOverview)', () {
      const settings = ProjectSettings(
        allowGalleryEvidence: true,
        preserveOriginalEvidence: true,
        requirePmClose: true,
        allowInspectorOwnerVisibility: true,
        blockingSeverities: ['critical', 'major'],
      );
      final parsedSettings = ProjectSettings.fromJson({
        'allow_gallery_evidence': settings.allowGalleryEvidence,
        'preserve_original_evidence': settings.preserveOriginalEvidence,
        'require_pm_close': settings.requirePmClose,
        'allow_inspector_owner_visibility':
            settings.allowInspectorOwnerVisibility,
        'blocking_severities': settings.blockingSeverities,
      });
      expect(parsedSettings.requirePmClose, isTrue);
      expect(parsedSettings.blockingSeverities, ['critical', 'major']);

      final project = Project.fromJson({
        'id': 'p-1',
        'code': 'MM-01',
        'name': 'Menara Menteng',
        'address': 'Jl. Menteng Raya, Jakarta Pusat',
        'status': 'active',
        'version': 3,
        'settings': {
          'preserve_original_evidence': true,
        },
      });
      expect(project.code, 'MM-01');
      expect(project.settings.preserveOriginalEvidence, isTrue);

      final policy = SlaPolicy.fromJson({
        'severity': 'critical',
        'hours': 24,
        'escalation': [
          {
            'level': 1,
            'after_overdue_hours': 4,
            'notify_roles': ['project_manager'],
          },
        ],
      });
      final copied = policy.copyWith(hours: 12);
      expect(copied.hours, 12);
      expect(copied.toJson()['hours'], 12);

      final bulkItem = BulkUnitItemResult.fromJson({
        'code': 'A-1203',
        'status': 'would_create',
      });
      expect(bulkItem.code, 'A-1203');

      final overview = AnalyticsOverview.fromJson({
        'as_of': '2026-12-01T10:00:00Z',
        'units': [
          {'key': 'total', 'value': 20},
          {'key': 'ready_for_handover', 'value': 9},
        ],
        'inspections': [
          {'key': 'approved', 'value': 12},
          {'key': 'scheduled', 'value': 4},
        ],
        'defects': [
          {'key': 'critical_open', 'value': 2},
          {'key': 'overdue', 'value': 3},
        ],
      });
      expect(overview.overdueDefects, 3);
      expect(overview.readyForHandover, 9);
      expect(overview.asOf, '2026-12-01T10:00:00Z');
    });
  });
}
