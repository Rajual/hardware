import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/service_locator.dart';

import 'app_router.dart';

/// Aplicación raíz: tema estándar o de alto contraste (Req. 17.10) y rutas.
///
/// Requiere que `setupServiceLocator` se haya ejecutado antes.
class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({this.locator, super.key});

  /// Localizador a usar; por defecto el global.
  final GetIt? locator;

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  late final GetIt _locator = widget.locator ?? serviceLocator;
  late final GoRouter _router = buildRouter(_locator);
  late final HighContrastController _contrast =
      _locator<HighContrastController>();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _contrast,
      builder: (context, highContrast, _) => MaterialApp.router(
        title: 'Hardware nativo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.forMode(highContrast: highContrast),
        routerConfig: _router,
      ),
    );
  }
}
