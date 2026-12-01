import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/check_imports_lib.dart';

void main() {
  group('ArchitectureChecker (M0-02)', () {
    test('current repository has zero import or hardcoded-color violations', () {
      final result = ArchitectureChecker(Directory.current).runAll();
      expect(result.entryPointsChecked, 4);
      expect(result.violations, isEmpty);
    });

    test('detects hardcoded Color(0x...) outside design_system/tokens/', () {
      final tmp = Directory.systemTemp.createTempSync('avenor_chk_');
      addTearDown(() => tmp.deleteSync(recursive: true));

      final badFile = File('${tmp.path}/lib/features/bad.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('final c = Color(0xFF123456);');

      expect(badFile.existsSync(), isTrue);
      final result = ArchitectureChecker(tmp).runAll();
      expect(
        result.violations.any((v) => v.rule == 'no-hardcoded-color'),
        isTrue,
      );
    });

    test('detects dev/ reachable from main_field.dart', () {
      final tmp = Directory.systemTemp.createTempSync('avenor_entry_');
      addTearDown(() => tmp.deleteSync(recursive: true));

      File('${tmp.path}/lib/dev/fake.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('class Fake {}');
      File('${tmp.path}/lib/main_field.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync("import 'dev/fake.dart';");

      final result = ArchitectureChecker(tmp).runAll();
      expect(
        result.violations.any((v) => v.rule == 'entry-boundary'),
        isTrue,
      );
    });
  });
}
