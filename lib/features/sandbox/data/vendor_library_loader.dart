import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/vendor_libraries.dart';

/// Reads a bundled library's code for the sandbox server, once per file.
class VendorLibraryLoader {
  VendorLibraryLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, String>{};

  /// The code served at [path] (such as `vendor/d3.js`), or null when no
  /// bundled library lives there.
  Future<String?> load(String path) async {
    final library = vendorLibraryAt(path);
    if (library == null) return null;
    final cached = _cache[path];
    if (cached != null) return cached;
    final code = await _bundle.loadString(library.assetPath, cache: false);
    return _cache[path] = code;
  }
}

/// Adds the bundled libraries' licences to the app's licence page.
void registerVendorLicenses({AssetBundle? bundle}) {
  final assets = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    for (final (packages, asset) in vendorLicenseNotices) {
      yield LicenseEntryWithLineBreaks(
        packages,
        await assets.loadString(asset),
      );
    }
  });
}
