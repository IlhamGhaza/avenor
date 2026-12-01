import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_answer_control.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/template_models.dart';
import '../../domain/repositories/template_repository.dart';

class AdminTemplatesController extends GetxController {
  AdminTemplatesController(this._repo);
  final TemplateRepository _repo;

  final state = Rx<ViewState<List<InspectionTemplate>>>(const Loading());
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.listTemplates();
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> createTemplate(String name) async {
    final res = await _repo.createTemplate(
      id: IdGen.v7(),
      name: name,
      categories: [
        TemplateCategory(
          id: IdGen.v7(),
          name: 'General',
          items: [
            TemplateItem(
              id: IdGen.v7(),
              label: 'Surface finish is clean and even',
            ),
          ],
        ),
      ],
    );
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class AdminTemplatesPage extends GetView<AdminTemplatesController> {
  const AdminTemplatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final perms = Get.find<PermissionService>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Templates')),
        floatingActionButton: perms.can('template.manage')
            ? FloatingActionButton.extended(
                onPressed: () => _showCreate(context),
                icon: const Icon(LucideIcons.plus),
                label: const Text('New template'),
              )
            : null,
        body: Obx(
          () => KStateView<List<InspectionTemplate>>(
            state: controller.state.value,
            onRetry: controller.load,
            emptyBuilder: (_) => const EmptyState(
              icon: LucideIcons.fileSpreadsheet,
              headline: 'No templates',
              message: 'Create an inspection template to get started.',
            ),
            builder: (context, items) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KSection(
                  title: 'Templates',
                  children: [
                    for (final t in items)
                      KListRow(
                        title: t.name,
                        supporting: t.latestVersionNumber != null
                            ? 'v${t.latestVersionNumber} published'
                            : 'Draft',
                        leading: Icon(
                          LucideIcons.fileSpreadsheet,
                          color: colors.structural,
                        ),
                        trailing: Icon(
                          LucideIcons.chevronRight,
                          color: colors.textSecondary,
                        ),
                        onTap: () => Get.toNamed<void>('/admin/templates/${t.id}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showCreate(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New template'),
        content: KTextField(label: 'Template name', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Create template',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.createTemplate(ctrl.text);
            },
          ),
        ],
      ),
    );
  }
}

class AdminTemplateEditorController extends GetxController {
  AdminTemplateEditorController(this._repo, this.templateId);
  final TemplateRepository _repo;
  final String templateId;

  final state = Rx<ViewState<InspectionTemplate>>(const Loading());
  final categories = <TemplateCategory>[].obs;
  final name = ''.obs;
  final isSaving = false.obs;
  final previewAnswers = <String, Object?>{}.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.getTemplate(templateId);
    switch (res) {
      case Ok(:final value):
        name.value = value.name;
        categories.assignAll(value.categories);
        state.value = Success(value);
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  void addCategory(String catName) {
    categories.add(TemplateCategory(id: IdGen.v7(), name: catName.trim(), items: const []));
  }

  void addItem(String categoryId, String label, {bool required = true}) {
    categories.assignAll([
      for (final c in categories)
        if (c.id == categoryId)
          TemplateCategory(
            id: c.id,
            name: c.name,
            items: [
              ...c.items,
              TemplateItem(id: IdGen.v7(), label: label.trim(), required: required),
            ],
          )
        else
          c,
    ]);
  }

  Future<void> saveDraft() async {
    final cur = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (cur == null || isSaving.value) return;
    if (TemplateConditionEvaluator.hasCycleOrInvalidRef(categories)) return;

    isSaving.value = true;
    final res = await _repo.updateTemplate(
      templateId: templateId,
      expectedVersion: cur.version,
      name: name.value,
      categories: categories.toList(),
    );
    isSaving.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> publish() async {
    if (isSaving.value) return;
    isSaving.value = true;
    final res = await _repo.publishTemplate(templateId);
    isSaving.value = false;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class AdminTemplateEditorPage extends GetView<AdminTemplateEditorController> {
  const AdminTemplateEditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: Obx(() => Text(controller.name.value.isEmpty ? 'Template' : controller.name.value)),
            actions: [
              KButton(
                label: 'Save draft',
                variant: KButtonVariant.tertiary,
                isCompact: true,
                onPressed: controller.saveDraft,
              ),
              KButton(
                label: 'Publish',
                isCompact: true,
                onPressed: controller.publish,
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Editor'),
                Tab(text: 'Preview'),
              ],
            ),
          ),
          body: Obx(
            () => KStateView<InspectionTemplate>(
              state: controller.state.value,
              onRetry: controller.load,
              builder: (context, _) => TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    children: [
                      KButton(
                        label: 'Add category',
                        variant: KButtonVariant.secondary,
                        onPressed: () => _showAddCategory(context),
                      ),
                      const SizedBox(height: KSpacing.s16),
                      for (final c in controller.categories) ...[
                        KSection(
                          title: c.name,
                          trailing: KButton(
                            label: 'Add item',
                            variant: KButtonVariant.tertiary,
                            isCompact: true,
                            onPressed: () => _showAddItem(context, c.id),
                          ),
                          children: [
                            for (final item in c.items)
                              KListRow(
                                title: item.label,
                                supporting:
                                    item.required ? 'Required' : 'Optional',
                              ),
                          ],
                        ),
                        const SizedBox(height: KSpacing.s12),
                      ],
                    ],
                  ),
                  ListView(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    children: [
                      for (final c in controller.categories) ...[
                        KSection(
                          title: c.name,
                          children: [
                            for (final item in c.items)
                              if (TemplateConditionEvaluator.isVisible(
                                item,
                                controller.previewAnswers,
                              ))
                                Padding(
                                  padding: const EdgeInsets.all(KSpacing.s12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.label),
                                      const SizedBox(height: KSpacing.s8),
                                      KAnswerControl(
                                        selected: switch (
                                            controller.previewAnswers[item.id]) {
                                          'pass' => ChecklistAnswer.pass,
                                          'fail' => ChecklistAnswer.fail,
                                          'na' => ChecklistAnswer.na,
                                          _ => null,
                                        },
                                        onChanged: (ans) =>
                                            controller.previewAnswers[item.id] =
                                                ans.name,
                                      ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                        const SizedBox(height: KSpacing.s12),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddCategory(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add category'),
        content: KTextField(label: 'Category name', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add category',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addCategory(ctrl.text);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddItem(BuildContext context, String categoryId) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add checklist item'),
        content: KTextField(label: 'Item prompt', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add item',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addItem(categoryId, ctrl.text);
            },
          ),
        ],
      ),
    );
  }
}
