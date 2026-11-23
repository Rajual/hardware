import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/theory_topic.dart';
import 'package:hardware/core/learning/code_insights.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/real_permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/core/platform/support_matrix.dart';

/// Plazo máximo para cancelar una suscripción al reiniciar (500 ms).
const Duration kFeatureSubscriptionCancelTimeout = Duration(milliseconds: 500);

/// Registro central de features y dependencias basado en `GetIt`.
class FeatureRegistry implements FeatureRegistrationContext {
  FeatureRegistry({
    required GetIt locator,
    required List<FeatureManifest> manifests,
    AppPlatform? platform,
    Map<ComponentId, Availability>? availability,
  })  : _locator = locator,
        _manifests = List.unmodifiable(manifests),
        platform = platform ?? detectCurrentPlatform(),
        _availability = availability {
    _validateManifests(manifests);
  }

  final GetIt _locator;
  final List<FeatureManifest> _manifests;
  final AppPlatform platform;
  Map<ComponentId, Availability>? _availability;

  final List<void Function()> _unregisters = [];
  final Set<StreamSubscription<dynamic>> _subscriptions = {};
  bool _registered = false;

  bool get isRegistered => _registered;
  List<FeatureManifest> get manifests => _manifests;

  static void _validateManifests(List<FeatureManifest> list) {
    final ids = <ComponentId>{};
    final featureIds = <String>{};
    for (final m in list) {
      if (!ids.add(m.id)) {
        throw DuplicateFeatureError(m.id.name);
      }
      if (!featureIds.add(m.featureId)) {
        throw DuplicateFeatureError(m.featureId);
      }
    }
  }

  /// Retorna el manifiesto registrado para [id], o null si aún no se ha migrado.
  FeatureManifest? manifestOf(ComponentId id) {
    for (final m in _manifests) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Disponibilidad vigente para [id].
  Availability availabilityOf(ComponentId id) {
    if (_availability != null && _availability!.containsKey(id)) {
      return _availability![id]!;
    }
    final manifest = manifestOf(id);
    if (manifest != null) {
      return manifest.availability[platform] ?? Availability.unsupported;
    }
    // Fallback legado mientras conviven componentes no migrados
    return supportMatrix[id]?[platform] ?? Availability.unsupported;
  }

  /// Todos los temas teóricos provistos por los features registrados.
  List<TheoryTopic> get theoryTopics {
    final list = <TheoryTopic>[];
    for (final m in _manifests) {
      list.addAll(m.theoryTopics);
    }
    return List.unmodifiable(list);
  }

  /// Todos los fragmentos de código provistos por los features registrados.
  List<CodeInsight> get codeInsights {
    final list = <CodeInsight>[];
    for (final m in _manifests) {
      list.addAll(m.codeInsights);
    }
    return List.unmodifiable(list);
  }

  /// Todos los requisitos de permisos provistos por los features registrados.
  List<PermissionRequirement> get permissions {
    final list = <PermissionRequirement>[];
    for (final m in _manifests) {
      list.addAll(m.permissions);
    }
    return List.unmodifiable(list);
  }

  @override
  T track<T extends StreamSubscription<dynamic>>(T subscription) {
    _subscriptions.add(subscription);
    return subscription;
  }

  @override
  void untrack(StreamSubscription<dynamic> subscription) {
    _subscriptions.remove(subscription);
  }

  @override
  void addLazy<T extends Object>(T Function() factory) {
    _locator.registerLazySingleton<T>(factory);
    _unregisters.add(() {
      if (_locator.isRegistered<T>()) _locator.unregister<T>();
    });
  }

  /// Cancela todas las suscripciones activas registradas con timeout de 500 ms.
  Future<void> cancelSubscriptions() async {
    final pending = _subscriptions.toList();
    _subscriptions.clear();
    await Future.wait(
      pending.map((s) async {
        try {
          await s.cancel().timeout(kFeatureSubscriptionCancelTimeout);
        } on Object catch (_) {
          // No debe bloquear el reinicio
        }
      }),
    );
  }

  /// Registra dependencias del kernel y de cada feature registrado.
  void register({Map<ComponentId, Availability>? availability}) {
    if (availability != null) _availability = availability;
    if (_registered) unregisterAll();

    // Dependencias comunes del kernel
    if (!_locator.isRegistered<PermissionGateway>()) {
      addLazy<PermissionGateway>(RealPermissionGateway.new);
    }
    if (!_locator.isRegistered<DeviceHardwareProbe>()) {
      addLazy<DeviceHardwareProbe>(NativeDeviceHardwareProbe.new);
    }

    // Registro de cada feature por manifiesto
    for (final manifest in _manifests) {
      manifest.registerDependencies(_locator, this);
    }

    _registered = true;
  }

  /// Elimina los registros efectuados en [locator].
  void unregisterAll() {
    for (final undo in _unregisters.reversed) {
      undo();
    }
    _unregisters.clear();
    _registered = false;
  }

  /// Actualiza disponibilidad y re-registra en caliente.
  Future<void> updateAvailability(Map<ComponentId, Availability> availability) async {
    await cancelSubscriptions();
    register(availability: availability);
  }

  /// Libera recursos.
  Future<void> dispose() async {
    await cancelSubscriptions();
    unregisterAll();
  }
}
