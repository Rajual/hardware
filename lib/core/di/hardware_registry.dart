import 'dart:async';

import 'package:get_it/get_it.dart';

import '../../data/audio/real_audio_player_service.dart';
import '../../data/audio/real_audio_recorder_service.dart';
import '../../data/biometrics/real_biometric_service.dart';
import '../../data/camera/real_camera_service.dart';
import '../../data/connectivity/real_ble_service.dart';
import '../../data/connectivity/real_network_service.dart';
import '../../data/connectivity/real_nfc_service.dart';
import '../../data/gps/http_ip_location_service.dart';
import '../../data/gps/real_gps_service.dart';
import '../../data/haptics/real_haptics_service.dart';
import '../../data/native/device_info_channel.dart';
import '../../data/native/native_ticker_channel.dart';
import '../../data/native/real_fibonacci_service.dart';
import '../../data/permissions/real_permission_gateway.dart';
import '../../data/sensors/real_accelerometer_service.dart';
import '../../data/sensors/real_barometer_service.dart';
import '../../data/sensors/real_gyroscope_service.dart';
import '../../data/sensors/real_light_sensor_service.dart';
import '../../data/sensors/real_magnetometer_service.dart';
import '../../data/sensors/real_proximity_service.dart';
import '../../data/system/real_battery_service.dart';
import '../../data/system/real_storage_service.dart';
import '../../domain/entities/availability.dart';
import '../../domain/entities/component_id.dart';
import '../../domain/services/services.dart';
import '../platform/platform_selector.dart';
import '../platform/support_matrix.dart';

/// Plazo máximo para cancelar una suscripción al reiniciar (Req. 15.10).
const Duration kSubscriptionCancelTimeout = Duration(milliseconds: 500);

/// Registro central de servicios de hardware en `get_it`.
///
/// Registra siempre la implementación real (`Real*`) de cada interfaz de
/// `lib/domain/services`: la aplicación usa exclusivamente hardware real. En
/// plataformas sin soporte (Req. 2.2: NFC fuera de Android/iOS, luz y
/// proximidad fuera de Android) la propia implementación real devuelve un
/// [UnsupportedFailure] tipado al operar; nunca se sustituye por una
/// implementación simulada.
class HardwareRegistry {
  HardwareRegistry({
    required GetIt locator,
    AppPlatform? platform,
    Map<ComponentId, Availability>? availability,
  }) : _locator = locator,
       platform = platform ?? detectCurrentPlatform(),
       _availability = availability;

  final GetIt _locator;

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
  T track<T extends StreamSubscription<dynamic>>(T subscription) {
    _subscriptions.add(subscription);
    return subscription;
  }

  /// Deja de seguir [subscription] (por ejemplo, tras cancelarla la demo).
  void untrack(StreamSubscription<dynamic> subscription) =>
      _subscriptions.remove(subscription);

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

    _add<BiometricService>(RealBiometricService.new);
    _add<AccelerometerService>(RealAccelerometerService.new);
    _add<GyroscopeService>(RealGyroscopeService.new);
    _add<MagnetometerService>(RealMagnetometerService.new);
    _add<BarometerService>(RealBarometerService.new);
    _add<LightSensorService>(RealLightSensorService.new);
    _add<ProximityService>(RealProximityService.new);

    _add<GpsService>(RealGpsService.new);
    _add<IpLocationService>(HttpIpLocationService.new);

    _add<CameraService>(RealCameraService.new);

    _add<NetworkService>(
      () => RealNetworkService(permissions: _locator<PermissionGateway>()),
    );
    _add<BleService>(RealBleService.new);
    _add<NfcService>(RealNfcService.new);

    _add<AudioRecorderService>(RealAudioRecorderService.new);
    _add<AudioPlayerService>(RealAudioPlayerService.new);
    _add<HapticsService>(RealHapticsService.new);
    _add<BatteryService>(RealBatteryService.new);
    _add<StorageService>(RealStorageService.documents);

    // Demos 15.x: canales nativos, FFI y vistas nativas.
    _add<DeviceInfoChannel>(RealDeviceInfoChannel.new);
    _add<NativeTickerChannel>(RealNativeTickerChannel.new);
    _add<FibonacciService>(RealFibonacciService.new);
  }
}
