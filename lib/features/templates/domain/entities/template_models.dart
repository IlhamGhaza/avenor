/// Pure Dart domain models & condition evaluator for inspection templates.
final class ItemCondition {
  const ItemCondition({
    required this.dependsOnItemId,
    required this.operator,
    required this.expectedValue,
  });

  final String dependsOnItemId;
  final String operator; // equals | not_equals | in
  final Object? expectedValue;

  Map<String, dynamic> toJson() => {
        'depends_on_item_id': dependsOnItemId,
        'operator': operator,
        'value': expectedValue,
      };

  factory ItemCondition.fromJson(Map<String, dynamic> json) => ItemCondition(
        dependsOnItemId: json['depends_on_item_id'] as String? ?? '',
        operator: json['operator'] as String? ?? 'equals',
        expectedValue: json['value'],
      );
}

final class TemplateItem {
  const TemplateItem({
    required this.id,
    required this.label,
    this.itemType = 'pass_fail_na',
    this.required = true,
    this.photoRequired = false,
    this.defaultDefectCategory = 'general',
    this.helpText,
    this.options = const [],
    this.condition,
  });

  final String id;
  final String label;
  final String itemType; // pass_fail_na | yes_no | choice | number | text
  final bool required;
  final bool photoRequired;
  final String defaultDefectCategory;
  final String? helpText;
  final List<String> options;
  final ItemCondition? condition;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'item_type': itemType,
        'required': required,
        'photo_required': photoRequired,
        'default_defect_category': defaultDefectCategory,
        if (helpText != null) 'help_text': helpText,
        if (options.isNotEmpty) 'options': options,
        if (condition != null) 'condition': condition!.toJson(),
      };

  factory TemplateItem.fromJson(Map<String, dynamic> json) => TemplateItem(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        itemType: json['item_type'] as String? ?? 'pass_fail_na',
        required: (json['required'] as bool?) ?? true,
        photoRequired: (json['photo_required'] as bool?) ?? false,
        defaultDefectCategory:
            json['default_defect_category'] as String? ?? 'general',
        helpText: json['help_text'] as String?,
        options: (json['options'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        condition: json['condition'] is Map<String, dynamic>
            ? ItemCondition.fromJson(json['condition'] as Map<String, dynamic>)
            : null,
      );
}

final class TemplateCategory {
  const TemplateCategory({
    required this.id,
    required this.name,
    required this.items,
  });

  final String id;
  final String name;
  final List<TemplateItem> items;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory TemplateCategory.fromJson(Map<String, dynamic> json) =>
      TemplateCategory(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        items: (json['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TemplateItem.fromJson)
            .toList(),
      );
}

final class InspectionTemplate {
  const InspectionTemplate({
    required this.id,
    required this.name,
    this.projectId,
    this.version = 1,
    this.latestVersionId,
    this.latestVersionNumber,
    this.categories = const [],
  });

  final String id;
  final String name;
  final String? projectId;
  final int version;
  final String? latestVersionId;
  final int? latestVersionNumber;
  final List<TemplateCategory> categories;

  factory InspectionTemplate.fromJson(Map<String, dynamic> json) {
    final draft = json['draft'] as Map<String, dynamic>?;
    final rawCats = (draft?['categories'] ?? json['categories']) as List<dynamic>? ??
        const [];
    return InspectionTemplate(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      projectId: json['project_id'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 1,
      latestVersionId: json['latest_version_id'] as String?,
      latestVersionNumber: (json['latest_version_number'] as num?)?.toInt(),
      categories: rawCats
          .whereType<Map<String, dynamic>>()
          .map(TemplateCategory.fromJson)
          .toList(),
    );
  }
}

final class TemplateVersion {
  const TemplateVersion({
    required this.id,
    required this.templateId,
    required this.name,
    required this.versionNumber,
    required this.categories,
  });

  final String id;
  final String templateId;
  final String name;
  final int versionNumber;
  final List<TemplateCategory> categories;

  factory TemplateVersion.fromJson(Map<String, dynamic> json) {
    final tree = json['tree'] as Map<String, dynamic>?;
    final rawCats =
        (tree?['categories'] ?? json['categories']) as List<dynamic>? ??
            const [];
    return TemplateVersion(
      id: json['id'] as String? ?? '',
      templateId: json['template_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      versionNumber: (json['version_number'] as num?)?.toInt() ?? 1,
      categories: rawCats
          .whereType<Map<String, dynamic>>()
          .map(TemplateCategory.fromJson)
          .toList(),
    );
  }
}

/// Evaluates item visibility conditions and detects cycles in template drafts.
abstract final class TemplateConditionEvaluator {
  static bool isVisible(
    TemplateItem item,
    Map<String, Object?> answersByItemId,
  ) {
    final cond = item.condition;
    if (cond == null) return true;
    final actual = answersByItemId[cond.dependsOnItemId];
    return switch (cond.operator) {
      'equals' => actual == cond.expectedValue,
      'not_equals' => actual != null && actual != cond.expectedValue,
      'in' => cond.expectedValue is List &&
          (cond.expectedValue as List).contains(actual),
      _ => true,
    };
  }

  /// Returns true if any condition forms a dependency cycle or references
  /// a missing item.
  static bool hasCycleOrInvalidRef(List<TemplateCategory> categories) {
    final items = <String, TemplateItem>{};
    for (final cat in categories) {
      for (final item in cat.items) {
        items[item.id] = item;
      }
    }
    for (final item in items.values) {
      final cond = item.condition;
      if (cond == null) continue;
      if (!items.containsKey(cond.dependsOnItemId)) return true;
      final visited = <String>{item.id};
      var cursor = cond.dependsOnItemId;
      while (true) {
        if (!visited.add(cursor)) return true;
        final next = items[cursor]?.condition?.dependsOnItemId;
        if (next == null) break;
        cursor = next;
      }
    }
    return false;
  }
}
