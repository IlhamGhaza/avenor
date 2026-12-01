import 'dart:io';

/// Parses `coverage/lcov.info` and reports line coverage by architectural layer
/// per `docs/05-delivery/TESTING_STRATEGY.md`:
/// - domain: 95% target
/// - sync engine: 90% target
/// - controllers & repositories: 80% target
/// - overall: reported (not gated)
///
/// Usage:
///   dart run tool/check_coverage.dart [--lcov=coverage/lcov.info] [--enforce]
void main(List<String> args) {
  var lcovPath = 'coverage/lcov.info';
  var enforce = false;
  var verbose = false;

  for (final arg in args) {
    if (arg.startsWith('--lcov=')) {
      lcovPath = arg.substring('--lcov='.length);
    } else if (arg == '--enforce') {
      enforce = true;
    } else if (arg == '--verbose' || arg == '-v') {
      verbose = true;
    }
  }

  final file = File(lcovPath);
  if (!file.existsSync()) {
    stderr.writeln('ERROR: $lcovPath not found. Run `flutter test --coverage` first.');
    exit(2);
  }

  final fileStats = <String, _HitTotal>{};
  String? currentFile;

  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.startsWith('SF:')) {
      currentFile = line.substring(3).replaceAll('\\', '/');
      fileStats.putIfAbsent(currentFile, _HitTotal.new);
    } else if (line.startsWith('DA:') && currentFile != null) {
      final parts = line.substring(3).split(',');
      if (parts.length >= 2) {
        final hits = int.tryParse(parts[1]) ?? 0;
        final stat = fileStats[currentFile]!;
        stat.total++;
        if (hits > 0) stat.hit++;
      }
    }
  }

  final buckets = <String, _HitTotal>{
    'domain': _HitTotal(),
    'sync_engine': _HitTotal(),
    'repositories': _HitTotal(),
    'controllers': _HitTotal(),
    'core': _HitTotal(),
    'design_system': _HitTotal(),
    'presentation': _HitTotal(),
  };
  final overall = _HitTotal();
  final lowFiles = <(double, int, int, String, String)>[];

  for (final entry in fileStats.entries) {
    final path = entry.key;
    if (_isExcluded(path)) continue;
    final stat = entry.value;
    if (stat.total == 0) continue;

    final bucket = _classify(path);
    buckets[bucket]!.add(stat);
    overall.add(stat);

    if (verbose || (stat.pct < 80.0 && (bucket == 'domain' || bucket == 'sync_engine' || bucket == 'repositories' || bucket == 'controllers'))) {
      lowFiles.add((stat.pct, stat.hit, stat.total, bucket, path));
    }
  }

  const targets = <String, double>{
    'domain': 95.0,
    'sync_engine': 90.0,
    'repositories': 80.0,
    'controllers': 80.0,
  };

  stdout.writeln('AVENOR Mobile — Coverage Report ($lcovPath)');
  stdout.writeln('------------------------------------------------------------');
  var failed = false;
  for (final entry in buckets.entries) {
    final name = entry.key;
    final stat = entry.value;
    final target = targets[name];
    final targetStr = target != null ? ' (target >= ${target.toStringAsFixed(0)}%)' : '';
    final status = target == null
        ? 'INFO'
        : (stat.pct >= target ? 'PASS' : 'MISS');
    if (enforce && target != null && stat.pct < target) {
      failed = true;
    }
    stdout.writeln(
      '${status.padRight(5)} ${name.padRight(15)} '
      '${stat.hit.toString().padLeft(5)}/${stat.total.toString().padLeft(5)} '
      '(${stat.pct.toStringAsFixed(1).padLeft(5)}%)$targetStr',
    );
  }
  stdout.writeln('------------------------------------------------------------');
  stdout.writeln(
    'TOTAL ${'overall'.padRight(15)} '
    '${overall.hit.toString().padLeft(5)}/${overall.total.toString().padLeft(5)} '
    '(${overall.pct.toStringAsFixed(1).padLeft(5)}%)',
  );

  if (lowFiles.isNotEmpty) {
    lowFiles.sort((a, b) => a.$1.compareTo(b.$1));
    stdout.writeln('\nFiles below target in gated layers:');
    for (final item in lowFiles.take(30)) {
      stdout.writeln(
        '  ${item.$1.toStringAsFixed(1).padLeft(5)}% '
        '(${item.$2.toString().padLeft(4)}/${item.$3.toString().padLeft(4)}) '
        '[${item.$4}] ${item.$5}',
      );
    }
  }

  if (failed) {
    stderr.writeln('\nCoverage enforcement failed.');
    exit(1);
  }
}

bool _isExcluded(String path) {
  return path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.contains('/l10n/') ||
      path.contains('/dev/') ||
      path.endsWith('main_field.dart') ||
      path.endsWith('main_admin.dart') ||
      path.endsWith('main_field_fake.dart') ||
      path.endsWith('main_admin_fake.dart');
}

String _classify(String path) {
  if (path.contains('/domain/')) return 'domain';
  if (path.contains('/core/sync/')) return 'sync_engine';
  if (path.contains('/data/') || path.contains('repository')) return 'repositories';
  if (path.contains('controller')) return 'controllers';
  if (path.contains('/core/')) return 'core';
  if (path.contains('/design_system/')) return 'design_system';
  return 'presentation';
}

class _HitTotal {
  int hit = 0;
  int total = 0;

  double get pct => total == 0 ? 100.0 : (hit * 100.0) / total;

  void add(_HitTotal other) {
    hit += other.hit;
    total += other.total;
  }
}
