import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/vendor_library_loader.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/vendor_libraries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled library and licence is in the app assets', () async {
    final loader = VendorLibraryLoader();
    for (final library in vendorLibraries) {
      final code = await loader.load(library.servedPath);
      expect(code, isNotNull, reason: library.file);
      expect(code!.length, greaterThan(1000), reason: library.file);
    }
    for (final (_, asset) in vendorLicenseNotices) {
      expect(File(asset).readAsStringSync(), contains('Permission'));
    }
    expect(await loader.load('vendor/jquery.js'), isNull);
    expect(await loader.load('lodash.js'), isNull);
  });

  test('the licence page lists every library', () async {
    registerVendorLicenses();
    final packages = <String>{};
    await for (final entry in LicenseRegistry.licenses) {
      packages.addAll(entry.packages);
    }
    for (final (names, _) in vendorLicenseNotices) {
      expect(packages, containsAll(names));
    }
  });
}
