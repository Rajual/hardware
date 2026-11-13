import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/di/hardware_registry.dart';
import '../core/lifecycle/lifecycle_coordinator.dart';
import '../core/platform/platform_selector.dart';
import '../data/audio/audio_temp_files.dart';
import '../data/camera/real_camera_service.dart';
import '../data/native/real_fibonacci_service.dart';
import '../data/system/real_storage_service.dart';
import '../domain/entities/component_id.dart';
import '../domain/services/services.dart';
import '../presentation/demos/accelerometer/bloc/accelerometer_bloc.dart';
import '../presentation/demos/accelerometer/view/accelerometer_view.dart';
import '../presentation/demos/audio/view/audio_view.dart';
import '../presentation/demos/barometer/bloc/barometer_bloc.dart';
import '../presentation/demos/barometer/view/barometer_view.dart';
import '../presentation/demos/battery/view/battery_view.dart';
import '../presentation/demos/biometrics/bloc/biometric_bloc.dart';
import '../presentation/demos/biometrics/view/biometric_view.dart';
import '../presentation/demos/ble/bloc/ble_bloc.dart';
import '../presentation/demos/ble/view/ble_view.dart';
import '../presentation/demos/camera/bloc/camera_bloc.dart';
import '../presentation/demos/camera/view/camera_view.dart';
import '../presentation/demos/ffi/bloc/ffi_cubit.dart';
import '../presentation/demos/ffi/view/ffi_view.dart';
import '../presentation/demos/gps/bloc/gps_bloc.dart';
import '../presentation/demos/gps/view/gps_view.dart';
import '../presentation/demos/gyroscope/bloc/gyroscope_bloc.dart';
import '../presentation/demos/gyroscope/view/gyroscope_view.dart';
import '../presentation/demos/haptics/bloc/haptics_cubit.dart';
import '../presentation/demos/haptics/view/haptics_view.dart';
import '../presentation/demos/input_peripherals/view/input_peripherals_view.dart';
import '../presentation/demos/light/bloc/light_bloc.dart';
import '../presentation/demos/light/view/light_view.dart';
import '../presentation/demos/magnetometer/bloc/magnetometer_bloc.dart';
import '../presentation/demos/magnetometer/view/magnetometer_view.dart';
import '../presentation/demos/multitouch/view/multitouch_view.dart';
import '../presentation/demos/network/bloc/network_bloc.dart';
import '../presentation/demos/network/view/network_view.dart';
import '../presentation/demos/nfc/bloc/nfc_bloc.dart';
import '../presentation/demos/nfc/view/nfc_view.dart';
import '../presentation/demos/platform_channels/bloc/platform_channels_cubit.dart';
import '../presentation/demos/platform_channels/view/platform_channels_view.dart';
import '../presentation/demos/platform_views/bloc/platform_views_cubit.dart';
import '../presentation/demos/platform_views/view/platform_views_view.dart';
import '../presentation/demos/proximity/bloc/proximity_bloc.dart';
import '../presentation/demos/proximity/view/proximity_view.dart';
import '../presentation/demos/storage/bloc/storage_bloc.dart';
import '../presentation/demos/storage/view/storage_view.dart';
import '../presentation/theory/theory_content.dart';

/// Ruta de la demo de [id].
String demoPath(ComponentId id) => '/demo/${id.name}';

/// Ruta de la teoría, desplazada al tema asociado a [id] (Req. 17.5, 17.6).
String theoryPath([ComponentId? id]) =>
    id == null ? '/theory' : '/theory?topic=${topicForDemo(id).id}';

/// Construye la demo de [id] con sus Bloc/Cubit y servicios obtenidos de
/// [locator] (Req. 15.3). Cada demo recibe el `LifecycleCoordinator`, la
/// `PermissionGateway` y el acceso al tema teórico que necesite.
///
/// Todos los servicios son implementaciones reales (`Real*`): la aplicación
/// no usa hardware simulado. Si un componente falla en tiempo de ejecución,
/// la propia demo muestra el error tipado con su acción de reintento.
Widget buildDemoPage(BuildContext context, ComponentId id, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  void openTheory() => unawaited(context.push(theoryPath(id)));

  switch (id) {
    case ComponentId.biometrics:
      return BlocProvider<BiometricBloc>(
        create: (_) =>
            BiometricBloc(service: locator<BiometricService>())
              ..add(const BiometricStarted()),
        child: BiometricView(onOpenTheory: openTheory),
      );

    case ComponentId.accelerometer:
      return BlocProvider<AccelerometerBloc>(
        create: (_) =>
            AccelerometerBloc(service: locator<AccelerometerService>())
              ..add(const AccelStarted()),
        child: AccelerometerView(
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.gps:
      return GpsView(
        createBloc: () => GpsBloc(
          gpsService: locator<GpsService>(),
          ipService: locator<IpLocationService>(),
        ),
        permissionGateway: locator<PermissionGateway>(),
        onOpenLocationSettings: () =>
            unawaited(locator<GpsService>().openLocationSettings()),
        onOpenTheory: openTheory,
        coordinator: coordinator,
      );

    case ComponentId.camera:
      return BlocProvider<CameraBloc>(
        create: (_) => CameraBloc(service: locator<CameraService>()),
        child: CameraView(
          gateway: locator<PermissionGateway>(),
          // Única implementación registrada: real, vía `camera`.
          previewBuilder: (ctx) =>
              (locator<CameraService>() as RealCameraService).buildPreview(ctx),
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.gyroscope:
      return BlocProvider<GyroscopeBloc>(
        create: (_) =>
            GyroscopeBloc(service: locator<GyroscopeService>())
              ..add(const SensorStarted()),
        child: GyroscopeView(
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.magnetometer:
      return BlocProvider<MagnetometerBloc>(
        create: (_) =>
            MagnetometerBloc(service: locator<MagnetometerService>())
              ..add(const SensorStarted()),
        child: MagnetometerView(
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.barometer:
      return BlocProvider<BarometerBloc>(
        create: (_) =>
            BarometerBloc(service: locator<BarometerService>())
              ..add(const SensorStarted()),
        child: BarometerView(
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.lightSensor:
      return BlocProvider<LightBloc>(
        create: (_) =>
            LightBloc(service: locator<LightSensorService>())
              ..add(const SensorStarted()),
        child: LightView(onOpenTheory: openTheory, coordinator: coordinator),
      );

    case ComponentId.proximity:
      return BlocProvider<ProximityBloc>(
        create: (_) =>
            ProximityBloc(service: locator<ProximityService>())
              ..add(const SensorStarted()),
        child: ProximityView(
          onOpenTheory: openTheory,
          coordinator: coordinator,
        ),
      );

    case ComponentId.multiTouch:
      return MultiTouchView(onOpenTheory: openTheory);

    case ComponentId.connectivity:
      return NetworkView(
        createBloc: () => NetworkBloc(service: locator<NetworkService>()),
        onOpenTheory: openTheory,
      );

    case ComponentId.ble:
      return BleView(
        createBloc: () => BleBloc(service: locator<BleService>()),
        permissionGateway: locator<PermissionGateway>(),
        onOpenTheory: openTheory,
      );

    case ComponentId.nfc:
      return NfcView(
        createBloc: () => NfcBloc(service: locator<NfcService>()),
        permissionGateway: locator<PermissionGateway>(),
        onOpenTheory: openTheory,
      );

    case ComponentId.audio:
      return AudioDemoPage(
        recorder: locator<AudioRecorderService>(),
        player: locator<AudioPlayerService>(),
        gateway: locator<PermissionGateway>(),
        deleteFiles: deleteAudioFiles,
        onOpenTheory: openTheory,
      );

    case ComponentId.haptics:
      return BlocProvider<HapticsCubit>(
        create: (_) => HapticsCubit(service: locator<HapticsService>())..init(),
        child: HapticsView(onOpenTheory: openTheory),
      );

    case ComponentId.battery:
      return BatteryDemoPage(
        service: locator<BatteryService>(),
        onOpenTheory: openTheory,
      );

    case ComponentId.storage:
      final documents = locator<StorageService>();
      StorageService? temporary;
      return StorageDemoPage(
        serviceFor: (location) => switch (location) {
          StorageLocation.documents => documents,
          StorageLocation.temporary =>
            temporary ??= RealStorageService.temporary(),
        },
        onOpenTheory: openTheory,
      );

    case ComponentId.inputPeripherals:
      final registry = locator<HardwareRegistry>();
      return InputPeripheralsDemoPage(
        isMobile:
            registry.platform == AppPlatform.android ||
            registry.platform == AppPlatform.ios,
        onOpenTheory: openTheory,
      );

    case ComponentId.platformChannels:
      return BlocProvider<PlatformChannelsCubit>(
        create: (_) => PlatformChannelsCubit(
          deviceChannel: locator<DeviceInfoChannel>(),
          tickerChannel: locator<NativeTickerChannel>(),
        ),
        child: PlatformChannelsView(onOpenTheory: openTheory),
      );

    case ComponentId.ffi:
      return BlocProvider<FfiCubit>(
        create: (_) {
          // Única implementación registrada: real, vía `dart:ffi`.
          final service = locator<FibonacciService>() as RealFibonacciService;
          return FfiCubit(
            compute: service.computeTimed,
            nativeAvailable: service.nativeAvailable,
          );
        },
        child: FfiView(onOpenTheory: openTheory),
      );

    case ComponentId.platformViews:
      return BlocProvider<PlatformViewsCubit>(
        create: (_) => PlatformViewsCubit(),
        child: PlatformViewsView(onOpenTheory: openTheory),
      );
  }
}
