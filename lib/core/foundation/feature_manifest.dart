import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

/// Contexto limitado que recibe un feature para registrar dependencias.
abstract interface class FeatureRegistrationContext {
  /// Registra una suscripción para cancelarla al reiniciar o actualizar.
  T track<T extends StreamSubscription<dynamic>>(T subscription);

  /// Deja de seguir una suscripción.
  void untrack(StreamSubscription<dynamic> subscription);

  /// Registra una factoría perezosa y recuerda cómo desregistrarla al apagar.
  void addLazy<T extends Object>(T Function() factory);
}

/// Firma de la función que registra dependencias de un feature en [locator].
typedef DependencyRegistrar = void Function(
  GetIt locator,
  FeatureRegistrationContext context,
);

/// Firma de la función que construye la vista principal de la demo.
typedef DemoBuilder = Widget Function(BuildContext context, GetIt locator);

/// Firma de la función que purga los datos locales creados por una demo.
typedef DataDeleter = Future<DeletionReport> Function(GetIt locator);

/// Firma de la sonda de verificación propia de un feature.
typedef FeatureProbeBuilder =
    Future<HardwareProbeDetail> Function(GetIt locator);

/// Requisito de permiso del sistema asociado a un feature.
@immutable
class PermissionRequirement {
  const PermissionRequirement({
    required this.label,
    required this.permission,
    this.platforms = AppPlatform.values,
  });

  final String label;
  final AppPermission permission;
  final List<AppPlatform> platforms;
}

/// Datos de presentación de la tarjeta del menú principal.
@immutable
class FeatureCard {
  const FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.category = 'Hardware',
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String category;
}

/// Manifiesto inmutable de un feature (módulo vertical de sensor).
///
/// Es la única fuente de verdad para conectar un sensor con el menú principal,
/// rutas, inyección de dependencias, temas teóricos y permisos.
@immutable
class FeatureManifest {
  const FeatureManifest({
    required this.id,
    required this.featureId,
    required this.card,
    required this.availability,
    required this.registerDependencies,
    required this.buildDemo,
    this.theoryTopics = const [],
    this.codeInsights = const [],
    this.permissions = const [],
    this.dataDeleter,
    this.probe,
  });

  final ComponentId id;
  final String featureId;
  final FeatureCard card;
  final Map<AppPlatform, Availability> availability;
  final DependencyRegistrar registerDependencies;
  final DemoBuilder buildDemo;
  final List<TheoryTopic> theoryTopics;
  final List<CodeInsight> codeInsights;
  final List<PermissionRequirement> permissions;
  final DataDeleter? dataDeleter;
  final FeatureProbeBuilder? probe;
}

/// Error lanzado cuando dos manifiestos comparten `id` o `featureId`.
class DuplicateFeatureError extends Error {
  DuplicateFeatureError(this.identifier);

  final String identifier;

  @override
  String toString() =>
      'DuplicateFeatureError: identificador de feature duplicado "$identifier"';
}

enum DeletionStatus { complete, incomplete }

/// Resultado del borrado de un archivo.
class DeletionResult extends Equatable {
  const DeletionResult({required this.path, required this.success});

  final String path;
  final bool success;

  @override
  List<Object?> get props => [path, success];
}

/// Informe de borrado de datos (Requisitos 14.9, 14.10).
class DeletionReport extends Equatable {
  const DeletionReport({
    required this.status,
    required this.attempted,
    required this.failed,
  });

  final DeletionStatus status;

  /// Archivos cuyo borrado se intentó (todos, aunque alguno falle).
  final int attempted;

  /// Rutas cuyo borrado falló.
  final List<String> failed;

  @override
  List<Object?> get props => [status, attempted, failed];
}

/// `incomplete` si y solo si al menos un borrado falló.
DeletionReport deletionReport(Iterable<DeletionResult> results) {
  final list = results.toList(growable: false);
  final failed = [
    for (final r in list)
      if (!r.success) r.path,
  ];
  return DeletionReport(
    status: failed.isEmpty
        ? DeletionStatus.complete
        : DeletionStatus.incomplete,
    attempted: list.length,
    failed: failed,
  );
}
