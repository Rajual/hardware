import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/features_catalog.dart';
import 'core/infra/service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  defaultHardwareRegistrar = registerCatalogDependencies;
  setupServiceLocator();
  runApp(const ShowcaseApp());
}
