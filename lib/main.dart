import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/di/service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Solo registra servicios (perezosos): no solicita permisos ni accede al
  // hardware durante el arranque (Req. 12.11, 15.6).
  setupServiceLocator();
  runApp(const ShowcaseApp());
}
