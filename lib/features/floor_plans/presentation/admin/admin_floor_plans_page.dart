import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/floor_plan_models.dart';
import '../../domain/repositories/floor_plan_repository.dart';

/// Controller for Admin Floor Plans (`A-LOC-01`, `M2-09`).
class AdminFloorPlansController extends GetxController {
  AdminFloorPlansController(this._repo, this.projectId);

  final FloorPlanRepository _repo;
  final String projectId;

  final state = Rx<ViewState<List<FloorPlanItem>>>(const Loading());
  final isUploading = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.listFloorPlans(projectId);
    switch (res) {
      case Ok(:final value):
        state.value = value.isEmpty ? const Empty() : Success(value);
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  Future<void> uploadSampleOrFile({
    required String name,
    String? filePath,
  }) async {
    if (name.trim().isEmpty) return;
    isUploading.value = true;
    try {
      String path = filePath ?? '';
      if (path.isEmpty) {
        final tmp = await getTemporaryDirectory();
        final file = File(p.join(tmp.path, 'floor_plan_${DateTime.now().millisecondsSinceEpoch}.png'));
        // Minimal 1x1 PNG header bytes for offline/dev testing.
        await file.writeAsBytes(const [
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        ]);
        path = file.path;
      }
      final res = await _repo.uploadFloorPlan(
        projectId: projectId,
        filePath: path,
        name: name.trim(),
      );
      switch (res) {
        case Ok():
          effects.emit(const ShowMessage(MessageKey.savedOnPhone));
          await load();
        case Err(:final failure):
          effects.emit(ShowFailure(failure));
      }
    } finally {
      isUploading.value = false;
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Admin Floor Plans management page (`A-LOC-01`, `FR-LOC-01`).
class AdminFloorPlansPage extends GetView<AdminFloorPlansController> {
  const AdminFloorPlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;

    return KEffectListener(
      bus: controller.effects,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Floor plans')),
        body: Obx(
          () => KStateView<List<FloorPlanItem>>(
            state: controller.state.value,
            onRetry: controller.load,
            messages: const KStateMessages(
              emptyHeadline: 'No floor plans yet',
              emptyMessage: 'Upload a floor plan image for a unit type or floor.',
            ),
            builder: (context, items) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KButton(
                  label: 'Upload floor plan',
                  icon: LucideIcons.upload,
                  isLoading: controller.isUploading.value,
                  onPressed: () => _showUploadDialog(context),
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: 'Uploaded plans (${items.length})',
                  children: [
                    for (final plan in items)
                      KListRow(
                        title: plan.name,
                        supporting: plan.unitTypeId != null
                            ? 'Unit type plan'
                            : 'Floor plan',
                        leading: Icon(
                          LucideIcons.map,
                          color: colors.structural,
                        ),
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

  Future<void> _showUploadDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Upload floor plan'),
        content: KTextField(
          controller: nameCtrl,
          label: 'Plan name',
          hint: 'e.g. Tower A — Type 2BR',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(nameCtrl.text.trim()),
            child: const Text('Upload'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    if (name != null && name.isNotEmpty) {
      await controller.uploadSampleOrFile(name: name);
    }
  }
}
