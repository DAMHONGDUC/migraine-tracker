import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every id comes from `SDId` (owner's rule, 2026-09-24): `SDId.unique()` for a
/// record, `SDId.owned()` for a user's document. A `Uuid()` beside it is a
/// second place ids are made, and the next derived id skips the owner.
void main() {
  test('no file in lib/ makes its own ids', () {
    final List<String> offenders = <String>[
      for (final FileSystemEntity file in Directory(
        'lib',
      ).listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('package:uuid/'))
          file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason: 'use SDId from package:system_design_core/common.dart',
    );
  });
}
