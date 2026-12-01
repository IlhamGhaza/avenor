import 'dart:collection';
import 'dart:io';

/// Single architecture or lint-guard violation.
final class CheckViolation {
  const CheckViolation({
    required this.rule,
    required this.file,
    required this.message,
  });

  final String rule;
  final String file;
  final String message;
}

/// Summary of running [ArchitectureChecker].
final class CheckResult {
  const CheckResult({
    required this.filesScanned,
    required this.entryPointsChecked,
    required this.violations,
  });

  final int filesScanned;
  final int entryPointsChecked;
  final List<CheckViolation> violations;
}

/// Enforces import boundaries and hardcoded-color rules in `lib/`.
class ArchitectureChecker {
  ArchitectureChecker(this.root, {this.packageName = 'avenor'});

  final Directory root;
  final String packageName;

  static final _importRegex = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  static final _hardcodedColorRegex = RegExp(
    r'\bColor\s*\(\s*0x[0-9A-Fa-f]+|\bColors\.',
  );

  CheckResult runAll() {
    final libDir = Directory('${root.path}${Platform.pathSeparator}lib');
    if (!libDir.existsSync()) {
      return const CheckResult(
        filesScanned: 0,
        entryPointsChecked: 0,
        violations: [],
      );
    }

    final dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
        .toList();

    final graph = <String, List<String>>{};
    final violations = <CheckViolation>[];

    for (final file in dartFiles) {
      final rel = _relativeToLib(file.path, libDir.path);
      final content = file.readAsStringSync();
      final imports = _extractImports(content);

      final resolvedLocal = <String>[];
      for (final imp in imports) {
        final target = _resolveLocalImport(imp, rel);
        if (target != null) {
          resolvedLocal.add(target);
        }
        _checkDirectImportRule(rel, imp, target, violations);
      }
      graph[rel] = resolvedLocal;

      _checkHardcodedColor(rel, content, violations);
    }

    var entryPointsChecked = 0;
    const entryRules = <String, List<RegExp>>{};
    final forbiddenByEntry = <String, List<RegExp>>{
      'main_field.dart': [
        RegExp(r'^dev/'),
        RegExp(r'^app/admin/'),
        RegExp(r'^features/[^/]+/presentation/admin/'),
      ],
      'main_admin.dart': [
        RegExp(r'^dev/'),
        RegExp(r'^app/field/'),
        RegExp(r'^features/[^/]+/presentation/field/'),
      ],
      'main_field_fake.dart': [
        RegExp(r'^app/admin/'),
        RegExp(r'^features/[^/]+/presentation/admin/'),
      ],
      'main_admin_fake.dart': [
        RegExp(r'^app/field/'),
        RegExp(r'^features/[^/]+/presentation/field/'),
      ],
    };
    assert(entryRules.isEmpty);

    for (final entry in forbiddenByEntry.entries) {
      if (!graph.containsKey(entry.key)) continue;
      entryPointsChecked++;
      final reachable = _walkReachable(entry.key, graph);
      for (final target in reachable) {
        for (final pattern in entry.value) {
          if (pattern.hasMatch(target)) {
            violations.add(
              CheckViolation(
                rule: 'entry-boundary',
                file: entry.key,
                message: 'Forbidden target "$target" is reachable from ${entry.key}',
              ),
            );
          }
        }
      }
    }

    return CheckResult(
      filesScanned: dartFiles.length,
      entryPointsChecked: entryPointsChecked,
      violations: violations,
    );
  }

  void _checkDirectImportRule(
    String sourceRel,
    String rawImport,
    String? targetRel,
    List<CheckViolation> violations,
  ) {
    // 1. design_system/** must only depend on Flutter & design_system/**.
    if (sourceRel.startsWith('design_system/')) {
      if (rawImport.startsWith('package:get/')) {
        violations.add(
          CheckViolation(
            rule: 'design-system-purity',
            file: sourceRel,
            message: 'design_system must not import GetX ($rawImport)',
          ),
        );
      }
      if (targetRel != null &&
          (targetRel.startsWith('features/') ||
              targetRel.startsWith('dev/') ||
              targetRel.startsWith('core/network/') ||
              targetRel.startsWith('core/database/') ||
              targetRel.startsWith('core/sync/'))) {
        violations.add(
          CheckViolation(
            rule: 'design-system-purity',
            file: sourceRel,
            message: 'design_system must not import $targetRel',
          ),
        );
      }
    }

    // 2. features/X/domain/** must be pure Dart.
    final domainMatch = RegExp(r'^features/([^/]+)/domain/').firstMatch(sourceRel);
    if (domainMatch != null) {
      final feature = domainMatch.group(1)!;
      if (rawImport.startsWith('package:flutter/') ||
          rawImport.startsWith('package:get/') ||
          rawImport.startsWith('package:dio/') ||
          rawImport.startsWith('package:drift/')) {
        violations.add(
          CheckViolation(
            rule: 'domain-purity',
            file: sourceRel,
            message: 'Domain layer must be pure Dart (found $rawImport)',
          ),
        );
      }
      if (targetRel != null) {
        final allowed = targetRel.startsWith('core/domain/') ||
            targetRel.startsWith('features/$feature/domain/');
        if (!allowed) {
          violations.add(
            CheckViolation(
              rule: 'domain-boundary',
              file: sourceRel,
              message: 'Domain may only import core/domain or own domain (found $targetRel)',
            ),
          );
        }
      }
    }

    // 3. features/X/data/** must not import other features' data or presentation.
    final dataMatch = RegExp(r'^features/([^/]+)/data/').firstMatch(sourceRel);
    if (dataMatch != null && targetRel != null) {
      final feature = dataMatch.group(1)!;
      final otherFeature = RegExp(r'^features/([^/]+)/(data|presentation)/')
          .firstMatch(targetRel);
      if (otherFeature != null && otherFeature.group(1) != feature) {
        violations.add(
          CheckViolation(
            rule: 'data-boundary',
            file: sourceRel,
            message: 'Feature data must not import $targetRel',
          ),
        );
      }
    }

    // 4. features/X/presentation/** must not import other features' data.
    final presMatch =
        RegExp(r'^features/([^/]+)/presentation/').firstMatch(sourceRel);
    if (presMatch != null && targetRel != null) {
      final feature = presMatch.group(1)!;
      final otherData = RegExp(r'^features/([^/]+)/data/').firstMatch(targetRel);
      if (otherData != null && otherData.group(1) != feature) {
        violations.add(
          CheckViolation(
            rule: 'presentation-boundary',
            file: sourceRel,
            message: 'Presentation must not import other feature data ($targetRel)',
          ),
        );
      }
    }
  }

  void _checkHardcodedColor(
    String sourceRel,
    String content,
    List<CheckViolation> violations,
  ) {
    if (sourceRel.startsWith('design_system/tokens/')) return;
    final lines = content.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trimLeft().startsWith('//')) continue;
      if (_hardcodedColorRegex.hasMatch(line)) {
        violations.add(
          CheckViolation(
            rule: 'no-hardcoded-color',
            file: '$sourceRel:${i + 1}',
            message: 'Hardcoded Color(0x...) or Colors.* outside design_system/tokens/',
          ),
        );
      }
    }
  }

  List<String> _extractImports(String content) {
    return _importRegex
        .allMatches(content)
        .map((m) => m.group(1)!)
        .toList();
  }

  String? _resolveLocalImport(String rawImport, String fromRel) {
    final pkgPrefix = 'package:$packageName/';
    if (rawImport.startsWith(pkgPrefix)) {
      return rawImport.substring(pkgPrefix.length);
    }
    if (rawImport.startsWith('package:') || rawImport.startsWith('dart:')) {
      return null;
    }
    final fromDir = fromRel.contains('/')
        ? fromRel.substring(0, fromRel.lastIndexOf('/'))
        : '';
    final segments = fromDir.isEmpty ? <String>[] : fromDir.split('/');
    for (final part in rawImport.split('/')) {
      if (part == '.' || part.isEmpty) continue;
      if (part == '..') {
        if (segments.isNotEmpty) segments.removeLast();
      } else {
        segments.add(part);
      }
    }
    return segments.join('/');
  }

  Set<String> _walkReachable(String start, Map<String, List<String>> graph) {
    final visited = <String>{};
    final queue = Queue<String>()..add(start);
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (!visited.add(current)) continue;
      for (final next in graph[current] ?? const <String>[]) {
        if (!visited.contains(next)) {
          queue.add(next);
        }
      }
    }
    return visited;
  }

  String _relativeToLib(String filePath, String libPath) {
    final normFile = filePath.replaceAll('\\', '/');
    final normLib = libPath.replaceAll('\\', '/');
    return normFile.substring(normLib.length + 1);
  }
}
