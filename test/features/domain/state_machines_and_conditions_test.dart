import 'package:avenor/features/defects/domain/entities/defect_models.dart';
import 'package:avenor/features/defects/domain/state_machine/defect_state_machine.dart';
import 'package:avenor/features/inspections/domain/entities/inspection_models.dart';
import 'package:avenor/features/inspections/domain/state_machine/inspection_state_machine.dart';
import 'package:avenor/features/templates/domain/entities/template_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TemplateConditionEvaluator', () {
    test('evaluates equals and not_equals conditions', () {
      const parent = TemplateItem(id: 'i1', label: 'Door present?');
      const child = TemplateItem(
        id: 'i2',
        label: 'Door latch smooth?',
        condition: ItemCondition(
          dependsOnItemId: 'i1',
          operator: 'equals',
          expectedValue: 'pass',
        ),
      );

      expect(TemplateConditionEvaluator.isVisible(parent, const {}), isTrue);
      expect(TemplateConditionEvaluator.isVisible(child, const {}), isFalse);
      expect(
        TemplateConditionEvaluator.isVisible(child, const {'i1': 'fail'}),
        isFalse,
      );
      expect(
        TemplateConditionEvaluator.isVisible(child, const {'i1': 'pass'}),
        isTrue,
      );
    });

    test('detects dependency cycles', () {
      const cats = [
        TemplateCategory(
          id: 'c1',
          name: 'General',
          items: [
            TemplateItem(
              id: 'a',
              label: 'A',
              condition: ItemCondition(
                dependsOnItemId: 'b',
                operator: 'equals',
                expectedValue: 'pass',
              ),
            ),
            TemplateItem(
              id: 'b',
              label: 'B',
              condition: ItemCondition(
                dependsOnItemId: 'a',
                operator: 'equals',
                expectedValue: 'pass',
              ),
            ),
          ],
        ),
      ];
      expect(TemplateConditionEvaluator.hasCycleOrInvalidRef(cats), isTrue);
    });
  });

  group('InspectionStateMachine', () {
    Inspection ins(String status) => Inspection(
          id: 'ins1',
          projectId: 'p1',
          unitId: 'u1',
          templateVersionId: 'tv1',
          status: status,
        );

    test('scheduled -> start (inspector) or cancel (PM)', () {
      expect(
        InspectionStateMachine.allowedActions(
          ins('scheduled'),
          canPerform: true,
          canReview: false,
          canSchedule: false,
        ),
        [InspectionAction.start],
      );
      expect(
        InspectionStateMachine.allowedActions(
          ins('submitted'),
          canPerform: false,
          canReview: true,
          canSchedule: false,
        ),
        [InspectionAction.approve, InspectionAction.returnForRevision],
      );
    });
  });

  group('DefectStateMachine', () {
    Defect def(String status) => Defect(
          id: 'd1',
          projectId: 'p1',
          unitId: 'u1',
          title: 'Crack',
          category: 'walls',
          severity: 'major',
          status: status,
        );

    test('enforces role actions per status', () {
      expect(
        DefectStateMachine.allowedActions(
          def('reported'),
          canAssign: true,
          canRepair: false,
          canVerify: false,
          canClose: false,
          canReopen: false,
          canVoid: true,
        ),
        [DefectAction.assign, DefectAction.voidDefect],
      );
      expect(
        DefectStateMachine.allowedActions(
          def('ready_for_verification'),
          canAssign: false,
          canRepair: false,
          canVerify: true,
          canClose: false,
          canReopen: false,
          canVoid: false,
        ),
        [DefectAction.verify, DefectAction.reject],
      );
      expect(
        DefectStateMachine.allowedActions(
          def('closed'),
          canAssign: false,
          canRepair: false,
          canVerify: false,
          canClose: false,
          canReopen: true,
          canVoid: false,
        ),
        [DefectAction.reopen],
      );
    });
  });
}
