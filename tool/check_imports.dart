import 'dart:io';

import 'src/check_imports_lib.dart';

void main(List<String> args) {
  final root = args.isNotEmpty ? Directory(args.first) : Directory.current;
  final result = ArchitectureChecker(root).runAll();

  if (result.violations.isEmpty) {
    stdout.writeln(
      'check_imports: OK (${result.filesScanned} files, '
      '${result.entryPointsChecked} entry points)',
    );
    return;
  }

  stderr.writeln(
    'check_imports: FAILED (${result.violations.length} violation(s)):',
  );
  for (final v in result.violations) {
    stderr.writeln('  [${v.rule}] ${v.file}: ${v.message}');
  }
  exitCode = 1;
}
