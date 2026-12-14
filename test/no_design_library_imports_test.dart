// The package must work the same in apps that use the SDK's Material
// library, the standalone material_ui / cupertino_ui packages, or neither.
// It can only do that if lib/ imports none of them.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib/ imports no design library', () {
    final banned = RegExp(
      r'''^\s*(import|export)\s+['"]package:('''
      r'flutter/material\.dart|flutter/cupertino\.dart|'
      r'''material_ui/|cupertino_ui/)''',
      multiLine: true,
    );
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (banned.hasMatch(entity.readAsStringSync())) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
