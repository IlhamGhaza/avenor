import 'package:get/get.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/project_models.dart';
import '../../domain/repositories/project_repository.dart';

class AdminOverviewController extends GetxController {
  AdminOverviewController(this._repo);
  final ProjectRepository _repo;

  final projects = <Project>[].obs;
  final buildings = <Building>[].obs;
  final selectedProjectId = RxnString();
  final selectedBuildingId = RxnString();
  final datePreset = 'all'.obs; // all | 7d | 30d | 90d | custom
  final fromDate = RxnString();
  final toDate = RxnString();
  final state = Rx<ViewState<AnalyticsOverview>>(const Loading());

  bool get hasActiveFilters =>
      selectedBuildingId.value != null ||
      fromDate.value != null ||
      toDate.value != null;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final prjRes = await _repo.listProjects();
    switch (prjRes) {
      case Err(:final failure):
        state.value = Failure(failure);
        return;
      case Ok(:final value):
        projects.assignAll(value);
        if (value.isEmpty) {
          state.value = const Empty();
          return;
        }
        selectedProjectId.value ??= value.first.id;
    }
    await _loadBuildings();
    await loadOverview();
  }

  Future<void> selectProject(String projectId) async {
    selectedProjectId.value = projectId;
    selectedBuildingId.value = null;
    await _loadBuildings();
    await loadOverview();
  }

  Future<void> selectBuilding(String? buildingId) async {
    selectedBuildingId.value = buildingId;
    await loadOverview();
  }

  Future<void> setDatePreset(String preset) async {
    datePreset.value = preset;
    if (preset == 'all') {
      fromDate.value = null;
      toDate.value = null;
    } else {
      final now = DateTime.now().toUtc();
      final days = switch (preset) {
        '7d' => 7,
        '30d' => 30,
        '90d' => 90,
        _ => 30,
      };
      fromDate.value = _isoDate(now.subtract(Duration(days: days)));
      toDate.value = _isoDate(now);
    }
    await loadOverview();
  }

  Future<void> setCustomDateRange(DateTime start, DateTime end) async {
    datePreset.value = 'custom';
    fromDate.value = _isoDate(start);
    toDate.value = _isoDate(end);
    await loadOverview();
  }

  Future<void> clearFilters() async {
    selectedBuildingId.value = null;
    datePreset.value = 'all';
    fromDate.value = null;
    toDate.value = null;
    await loadOverview();
  }

  Future<void> _loadBuildings() async {
    final pid = selectedProjectId.value;
    if (pid == null) return;
    final bRes = await _repo.listBuildings(pid);
    if (bRes case Ok(:final value)) {
      buildings.assignAll(value);
    } else {
      buildings.clear();
    }
  }

  Future<void> loadOverview() async {
    final pid = selectedProjectId.value;
    if (pid == null) return;
    state.value = const Loading();
    final res = await _repo.getAnalyticsOverview(
      pid,
      buildingId: selectedBuildingId.value,
      from: fromDate.value,
      to: toDate.value,
    );
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  static String _isoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class AdminProjectsController extends GetxController {
  AdminProjectsController(this._repo);
  final ProjectRepository _repo;

  final state = Rx<ViewState<List<Project>>>(const Loading());
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.listProjects();
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> createProject({
    required String code,
    required String name,
    String? address,
  }) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _repo.createProject(
      id: IdGen.v7(),
      code: code,
      name: name,
      address: address,
    );
    isSubmitting.value = false;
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

class AdminProjectTreeController extends GetxController {
  AdminProjectTreeController(this._repo, this.projectId);
  final ProjectRepository _repo;
  final String projectId;

  final project = Rxn<Project>();
  final buildings = <Building>[].obs;
  final floorsByBuilding = <String, List<Floor>>{}.obs;
  final units = <PropertyUnit>[].obs;
  final unitTypes = <UnitType>[].obs;
  final state = Rx<ViewState<List<Building>>>(const Loading());
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final pRes = await _repo.getProject(projectId);
    if (pRes case Ok(:final value)) project.value = value;

    final utRes = await _repo.listUnitTypes(projectId);
    if (utRes case Ok(:final value)) unitTypes.assignAll(value);

    final uRes = await _repo.listUnits(projectId);
    if (uRes case Ok(:final value)) units.assignAll(value);

    final bRes = await _repo.listBuildings(projectId);
    switch (bRes) {
      case Err(:final failure):
        state.value = Failure(failure);
      case Ok(:final value):
        buildings.assignAll(value);
        for (final b in value) {
          final fRes = await _repo.listFloors(b.id);
          if (fRes case Ok(value: final floors)) {
            floorsByBuilding[b.id] = floors;
          }
        }
        state.value = value.isEmpty ? const Empty() : Success(value);
    }
  }

  Future<void> addBuilding(String name) async {
    final res = await _repo.createBuilding(
      projectId: projectId,
      id: IdGen.v7(),
      name: name,
      sortOrder: buildings.length + 1,
    );
    switch (res) {
      case Ok():
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> addFloor(String buildingId, String label, int levelIndex) async {
    final res = await _repo.createFloor(
      buildingId: buildingId,
      id: IdGen.v7(),
      label: label,
      levelIndex: levelIndex,
    );
    switch (res) {
      case Ok():
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> addUnitType(
    String name,
    double areaSqm,
    List<String> rooms,
  ) async {
    final res = await _repo.createUnitType(
      projectId: projectId,
      id: IdGen.v7(),
      name: name,
      areaSqm: areaSqm,
      roomNames: rooms,
    );
    switch (res) {
      case Ok():
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> updateSettings(ProjectSettings next) async {
    final p = project.value;
    if (p == null) return;
    final res = await _repo.updateProject(
      projectId: projectId,
      expectedVersion: p.version,
      settings: next,
    );
    switch (res) {
      case Ok(:final value):
        project.value = value;
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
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

class AdminBulkUnitsController extends GetxController {
  AdminBulkUnitsController(this._repo, this.projectId);
  final ProjectRepository _repo;
  final String projectId;

  final buildings = <Building>[].obs;
  final unitTypes = <UnitType>[].obs;
  final selectedBuildingId = RxnString();
  final selectedUnitTypeId = RxnString();
  final previewResults = <BulkUnitItemResult>[].obs;
  final isLoading = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final bRes = await _repo.listBuildings(projectId);
    if (bRes case Ok(:final value)) {
      buildings.assignAll(value);
      selectedBuildingId.value = value.firstOrNull?.id;
    }
    final utRes = await _repo.listUnitTypes(projectId);
    if (utRes case Ok(:final value)) {
      unitTypes.assignAll(value);
      selectedUnitTypeId.value = value.firstOrNull?.id;
    }
  }

  Future<void> runBulk({
    required bool dryRun,
    required int floorFrom,
    required int floorTo,
    required int numberFrom,
    required int numberTo,
    required String codePattern,
  }) async {
    final bId = selectedBuildingId.value;
    final utId = selectedUnitTypeId.value;
    if (bId == null || utId == null || isLoading.value) return;

    isLoading.value = true;
    final res = await _repo.bulkCreateUnits(
      projectId: projectId,
      dryRun: dryRun,
      buildingId: bId,
      floorFrom: floorFrom,
      floorTo: floorTo,
      numberFrom: numberFrom,
      numberTo: numberTo,
      pad: 2,
      codePattern: codePattern,
      unitTypeId: utId,
    );
    isLoading.value = false;

    switch (res) {
      case Ok(:final value):
        previewResults.assignAll(value);
        if (!dryRun) {
          effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        }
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

class AdminSlaController extends GetxController {
  AdminSlaController(this._repo);
  final ProjectRepository _repo;

  final projects = <Project>[].obs;
  final selectedProjectId = RxnString();
  final state = Rx<ViewState<List<SlaPolicy>>>(const Loading());
  final policies = <SlaPolicy>[].obs;
  final isSaving = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final res = await _repo.listProjects();
    if (res case Ok(:final value)) {
      projects.assignAll(value);
      if (value.isNotEmpty) {
        selectedProjectId.value = value.first.id;
        await loadSla(value.first.id);
      } else {
        state.value = const Empty();
      }
    } else if (res case Err(:final failure)) {
      state.value = Failure(failure);
    }
  }

  Future<void> loadSla(String projectId) async {
    selectedProjectId.value = projectId;
    state.value = const Loading();
    final res = await _repo.getSla(projectId);
    switch (res) {
      case Ok(:final value):
        policies.assignAll(value);
        state.value = value.isEmpty ? const Empty() : Success(value);
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  void updateHours(String severity, int hours) {
    policies.assignAll([
      for (final p in policies)
        p.severity == severity ? p.copyWith(hours: hours) : p,
    ]);
  }

  void addEscalationRule(String severity, SlaEscalationRule rule) {
    policies.assignAll([
      for (final p in policies)
        if (p.severity == severity)
          p.copyWith(
            escalation: [...p.escalation, rule]
              ..sort((a, b) => a.level.compareTo(b.level)),
          )
        else
          p,
    ]);
  }

  void removeEscalationRule(String severity, int index) {
    policies.assignAll([
      for (final p in policies)
        if (p.severity == severity && index >= 0 && index < p.escalation.length)
          p.copyWith(
            escalation: [
              for (var i = 0; i < p.escalation.length; i++)
                if (i != index) p.escalation[i],
            ],
          )
        else
          p,
    ]);
  }

  Future<void> save() async {
    final pid = selectedProjectId.value;
    if (pid == null || isSaving.value) return;
    isSaving.value = true;
    final res = await _repo.updateSla(pid, policies.toList());
    isSaving.value = false;
    switch (res) {
      case Ok(:final value):
        policies.assignAll(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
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
