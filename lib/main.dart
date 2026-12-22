import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/sandbox/data/vendor_library_loader.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerVendorLicenses();
  runApp(const JsFirstPrinciplesApp());
}
