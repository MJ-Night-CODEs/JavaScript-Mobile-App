/// Third-party libraries bundled with the app so lessons and the JS
/// Compiler can use them offline. Pages load them from `vendor/<file>`.
class VendorLibrary {
  const VendorLibrary({
    required this.file,
    required this.name,
    required this.version,
    required this.licenseAsset,
    required this.usage,
  });

  /// The file name served at `vendor/<file>`.
  final String file;
  final String name;
  final String version;

  /// The licence text shipped in the app's assets.
  final String licenseAsset;

  /// How a page uses it, for example `<script src="vendor/lodash.js">`.
  final String usage;

  String get assetPath => 'assets/vendor/$file';
  String get servedPath => 'vendor/$file';
}

const vendorLibraries = <VendorLibrary>[
  VendorLibrary(
    file: 'lodash.js',
    name: 'Lodash',
    version: '4.18.1',
    licenseAsset: 'assets/vendor/licenses/lodash.txt',
    usage: '<script src="vendor/lodash.js"></script> defines _',
  ),
  VendorLibrary(
    file: 'dayjs.js',
    name: 'Day.js',
    version: '1.11.23',
    licenseAsset: 'assets/vendor/licenses/dayjs.txt',
    usage: '<script src="vendor/dayjs.js"></script> defines dayjs',
  ),
  VendorLibrary(
    file: 'dayjs-relative-time.js',
    name: 'Day.js relativeTime plugin',
    version: '1.11.23',
    licenseAsset: 'assets/vendor/licenses/dayjs.txt',
    usage: '<script src="vendor/dayjs-relative-time.js"></script> defines dayjs_plugin_relativeTime',
  ),
  VendorLibrary(
    file: 'chart.js',
    name: 'Chart.js',
    version: '4.6.3',
    licenseAsset: 'assets/vendor/licenses/chartjs.txt',
    usage: '<script src="vendor/chart.js"></script> defines Chart',
  ),
  VendorLibrary(
    file: 'd3.js',
    name: 'D3',
    version: '7.9.2',
    licenseAsset: 'assets/vendor/licenses/d3.txt',
    usage: '<script src="vendor/d3.js"></script> defines d3',
  ),
  VendorLibrary(
    file: 'alpine.js',
    name: 'Alpine.js (CSP build)',
    version: '3.17.6',
    licenseAsset: 'assets/vendor/licenses/alpinejs.txt',
    usage: '<script defer src="vendor/alpine.js"></script> defines Alpine and starts it',
  ),
  VendorLibrary(
    file: 'alpine.esm.js',
    name: 'Alpine.js (CSP build, module)',
    version: '3.17.6',
    licenseAsset: 'assets/vendor/licenses/alpinejs.txt',
    usage: "import Alpine from './vendor/alpine.esm.js'",
  ),
];

/// The library served at [path], such as `vendor/d3.js`, if there is one.
VendorLibrary? vendorLibraryAt(String path) {
  for (final library in vendorLibraries) {
    if (library.servedPath == path) return library;
  }
  return null;
}

/// Licence notices for the About screen: package names and licence asset.
/// Alpine's CSP build includes parts of Vue, under the MIT licence.
const vendorLicenseNotices = <(List<String>, String)>[
  (['Lodash 4.18.1'], 'assets/vendor/licenses/lodash.txt'),
  (['Day.js 1.11.23'], 'assets/vendor/licenses/dayjs.txt'),
  (['Chart.js 4.6.3'], 'assets/vendor/licenses/chartjs.txt'),
  (['D3 7.9.2'], 'assets/vendor/licenses/d3.txt'),
  (['Alpine.js 3.17.6'], 'assets/vendor/licenses/alpinejs.txt'),
  (
    [
      '@vue/reactivity 3.5.41 (in Alpine.js)',
      '@vue/shared 3.5.41 (in Alpine.js)',
    ],
    'assets/vendor/licenses/vue.txt',
  ),
];
