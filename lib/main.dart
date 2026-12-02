import 'package:flutter/widgets.dart';
import 'package:hardware/core/foundation/service_locator.dart';

import 'app/app.dart';
import 'app/features_catalog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  defaultHardwareRegistrar = registerCatalogDependencies;
  setupServiceLocator();
  runApp(const ShowcaseApp());
}
