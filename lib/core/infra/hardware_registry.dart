import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/real_permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

import '../platform/platform_selector.dart';
import '../platform/support_matrix.dart';

/// Plazo máximo para cancelar una suscripción al reiniciar (Req. 15.10).
const Duration kSubscriptionCancelTimeout = Duration(milliseconds: 500);

/// Función que registra las dependencias en [locator] usando el contexto [context].
typedef HardwareRegistrar = void Function(
  GetIt locator,
  FeatureRegistrationContext context,
);

/// Registro central de servicios de hardware en `get_it`.
///
/// Implementa [FeatureRegistrationContext] para registrar dependencias
/// de forma perezosa y desacoplada del kernel.
class HardwareRegistry implements FeatureRegistrationContext {
  HardwareRegistry({
    required GetIt locator,
    AppPlatform? platform,
    Map<ComponentId, Availability>? availability,
    HardwareRegistrar? registrar,
  }) : _locator = locator,
       platform = platform ?? detectCurrentPlatform(),
       _availability = availability,
       _registrar = registrar;

  final GetIt _locator;
  final HardwareRegistrar? _registrar;

  /// Plataforma sobre la que se deciden las implementaciones.
  final AppPlatform platform;

  Map<ComponentId, Availability>? _availability;
  final List<void Function()> _unregisters = [];
  final Set<StreamSubscription<dynamic>> _subscriptions = {};
  bool _registered = false;

  bool get isRegistered => _registered;

  /// Disponibilidad vigente; por defecto, la de la matriz de soporte.
  Availability availabilityOf(ComponentId id) =>
      _availability?[id] ??
      supportMatrix[id]?[platform] ??
      Availability.unsupported;

  /// Registra una suscripción para cancelarla al reiniciar el registro.
  @override
  T track<T extends StreamSubscription<dynamic>>(T subscription) {
    _subscriptions.add(subscription);
    return subscription;
  }

  /// Deja de seguir [subscription] (por ejemplo, tras cancelarla la demo).
  @override
  void untrack(StreamSubscription<dynamic> subscription) =>
      _subscriptions.remove(subscription);

  @override
  void addLazy<T extends Object>(T Function() factory) => _add<T>(factory);

  /// Cancela todas las suscripciones seguidas, con un plazo de 500 ms cada una.
  Future<void> cancelSubscriptions() async {
    final pending = _subscriptions.toList();
    _subscriptions.clear();
    await Future.wait(
      pending.map((s) async {
        try {
          await s.cancel().timeout(kSubscriptionCancelTimeout);
        } on Object catch (_) {
          // Una cancelación fallida no debe impedir el reinicio.
        }
      }),
    );
  }

  /// Registra los servicios con la disponibilidad indicada (si se pasa).
  void register({Map<ComponentId, Availability>? availability}) {
    if (availability != null) _availability = availability;
    if (_registered) unregisterAll();
    _registerAll();
    _registered = true;
  }

  /// Elimina los registros hechos por este registro.
  void unregisterAll() {
    for (final undo in _unregisters.reversed) {
      undo();
    }
    _unregisters.clear();
    _registered = false;
  }

  /// Actualiza la disponibilidad y re-registra en caliente.
  Future<void> updateAvailability(
    Map<ComponentId, Availability> availability,
  ) async {
    await cancelSubscriptions();
    register(availability: availability);
  }

  /// Libera suscripciones y registros.
  Future<void> dispose() async {
    await cancelSubscriptions();
    unregisterAll();
  }

  void _add<T extends Object>(T Function() factory) {
    _locator.registerLazySingleton<T>(factory);
    _unregisters.add(() {
      if (_locator.isRegistered<T>()) _locator.unregister<T>();
    });
  }

  void _registerAll() {
    _add<PermissionGateway>(RealPermissionGateway.new);
    _add<DeviceHardwareProbe>(NativeDeviceHardwareProbe.new);
    _registrar?.call(_locator, this);
  }
}
