import 'package:hardware/core/feature/component_id.dart';

/// Fragmento real de código de la app que ilustra cómo funciona un hardware.
///
/// [snippet] debe aparecer, tras normalizar espacios, dentro del archivo
/// [sourcePath]. Una prueba arquitectónica lo verifica para que la
/// documentación no se desfase del código.
class CodeInsight {
  const CodeInsight({
    required this.id,
    required this.sourcePath,
    required this.snippet,
    required this.summaryLabel,
    required this.relatedDemo,
  });

  /// Identificador estable del fragmento (se usa en los mensajes de prueba).
  final String id;

  /// Ruta del archivo de origen, relativa a la raíz del proyecto.
  final String sourcePath;

  /// Texto copiado literalmente del archivo de origen.
  final String snippet;

  /// Etiqueta semántica que resume qué hace el fragmento.
  final String summaryLabel;

  /// Demo a la que pertenece el fragmento.
  final ComponentId relatedDemo;
}

/// Fragmentos literales auditados para los 21 módulos de hardware.
const List<CodeInsight> kCodeInsights = [
  CodeInsight(
    id: 'accelerometer',
    sourcePath: 'lib/features/accelerometer/data/real_accelerometer_service.dart',
    snippet: r'''
      final events = _factory(Duration(milliseconds: rate.milliseconds));
      await for (final e in events) {
        yield right(AccelSample(x: e.x, y: e.y, z: e.z, at: _clock()));''',
    summaryLabel: 'Código que lee los eventos del acelerómetro y los convierte en muestras con los ejes X, Y y Z',
    relatedDemo: ComponentId.accelerometer,
  ),
  CodeInsight(
    id: 'gyroscope',
    sourcePath: 'lib/features/gyroscope/data/real_gyroscope_service.dart',
    snippet: r'''
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>
      adaptSensorStream<GyroscopeEvent, GyroscopeSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => GyroscopeSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el giroscopio',
      );''',
    summaryLabel: 'Código que adapta el stream del giroscopio a muestras angulares en rad/s',
    relatedDemo: ComponentId.gyroscope,
  ),
  CodeInsight(
    id: 'magnetometer',
    sourcePath: 'lib/features/magnetometer/data/real_magnetometer_service.dart',
    snippet: r'''
  Stream<Result<MagnetometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<MagnetometerEvent, MagnetometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => MagnetometerSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el magnetómetro',
      );''',
    summaryLabel: 'Código que lee el campo magnético ambiental en microteslas (µT)',
    relatedDemo: ComponentId.magnetometer,
  ),
  CodeInsight(
    id: 'barometer',
    sourcePath: 'lib/features/barometer/data/real_barometer_service.dart',
    snippet: r'''
  Stream<Result<BarometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<BarometerEvent, BarometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => BarometerSample(hectopascals: e.pressure, at: _clock()),
        sensorName: 'el barómetro',
      );''',
    summaryLabel: 'Código que adapta el flujo del barómetro a lecturas en hectopascales (hPa)',
    relatedDemo: ComponentId.barometer,
  ),
  CodeInsight(
    id: 'light',
    sourcePath: 'lib/features/light_sensor/data/real_light_sensor_service.dart',
    snippet: r'''
  Stream<Result<double>> watch() => adaptSensorStream<dynamic, double>(
    source: _factory,
    map: (e) => e is num && e.isFinite ? e.toDouble() : 0,
    sensorName: 'el sensor de luz',
  );
}''',
    summaryLabel: 'Código que convierte los eventos del sensor de luz en valores de lux',
    relatedDemo: ComponentId.lightSensor,
  ),
  CodeInsight(
    id: 'proximity',
    sourcePath: 'lib/features/proximity/data/real_proximity_service.dart',
    snippet: r'''
  @override
  Stream<Result<ProximitySample>> watchDetailed() =>
      adaptSensorStream<dynamic, ProximitySample>(
        source: _factory,
        map: ProximitySample.fromDynamic,
        sensorName: 'el sensor de proximidad',
      );''',
    summaryLabel: 'Código que escucha el EventChannel nativo hardware/proximity con fusión óptica',
    relatedDemo: ComponentId.proximity,
  ),
  CodeInsight(
    id: 'gps',
    sourcePath: 'lib/features/gps/data/real_gps_service.dart',
    snippet: r'''
    final stream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: _toAccuracy(accuracy),
        distanceFilter: clampDistanceFilter(distanceFilterMeters),
      ),
    );''',
    summaryLabel: 'Código que abre el flujo de posiciones del GPS con una precisión y un filtro de distancia',
    relatedDemo: ComponentId.gps,
  ),
  CodeInsight(
    id: 'connectivity',
    sourcePath: 'lib/features/connectivity/data/real_network_service.dart',
    snippet: r'''
  @override
  Future<Result<NetworkInfo>> current() => guard(() async {
    final results = await _check();
    return _build(results);
  });''',
    summaryLabel: 'Código que consulta el estado actual de conectividad y construye NetworkInfo',
    relatedDemo: ComponentId.connectivity,
  ),
  CodeInsight(
    id: 'ble',
    sourcePath: 'lib/features/ble/data/real_ble_service.dart',
    snippet: r'''
          results = FlutterBluePlus.onScanResults.listen(
            (list) {
              if (!controller.isClosed) {
                controller.add(right(list.map(_toDevice).toList()));
              }
            },''',
    summaryLabel: 'Código que escucha los resultados de escaneo BLE y los transforma a entidades BleDevice',
    relatedDemo: ComponentId.ble,
  ),
  CodeInsight(
    id: 'nfc',
    sourcePath: 'lib/features/nfc/data/real_nfc_service.dart',
    snippet: r'''
  Future<Result<NfcTagData>> readTag({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final r = await _runSession<NfcTagData>(timeout, (tag) async {
      final message = await _readMessage(tag);
      return NfcTagData(
        technology: _technology(tag),
        records: message?.records.map(_describeRecord).toList() ?? const [],
      );
    });
    return r;''',
    summaryLabel: 'Código que abre una sesión NFC con tiempo límite y decodifica los registros NDEF',
    relatedDemo: ComponentId.nfc,
  ),
  CodeInsight(
    id: 'battery',
    sourcePath: 'lib/features/battery/data/real_battery_service.dart',
    snippet: r'''
  Future<BatteryStatus> _read() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;
    return BatteryStatus(
      level: normalizeBattery(level),
      state: mapBatteryState(state),
    );
  }''',
    summaryLabel: 'Código que lee el nivel porcentual y el estado de carga de la batería',
    relatedDemo: ComponentId.battery,
  ),
  CodeInsight(
    id: 'camera',
    sourcePath: 'lib/features/camera/data/real_camera_service.dart',
    snippet: r'''
  @override
  Future<Result<List<CameraLens>>> availableLenses() => _run(() async {
    final cams = await _loadCameras();
    return cams.map((c) => _toLens(c.lensDirection)).toSet().toList();
  });''',
    summaryLabel: 'Código que descubre las lentes de cámara disponibles y las mapea al dominio',
    relatedDemo: ComponentId.camera,
  ),
  CodeInsight(
    id: 'audio',
    sourcePath: 'lib/features/audio/data/real_audio_recorder_service.dart',
    snippet: r'''
  @override
  Future<Result<void>> start() => guard(() async {
    if (await _recorder.isRecording()) {
      throw const DeviceBusyFailure('El micrófono ya está en uso');
    }
    final path = await _tempPath();
    await _recorder.start(const RecordConfig(), path: path);
  });''',
    summaryLabel: 'Código que inicia la grabación de micrófono en un archivo del directorio temporal',
    relatedDemo: ComponentId.audio,
  ),
  CodeInsight(
    id: 'biometrics',
    sourcePath: 'lib/features/biometrics/data/real_biometric_service.dart',
    snippet: r'''
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
      );
      return right(ok);''',
    summaryLabel: 'Código que solicita autenticación biométrica en el enclave seguro del dispositivo',
    relatedDemo: ComponentId.biometrics,
  ),
  CodeInsight(
    id: 'haptics',
    sourcePath: 'lib/features/haptics/data/real_haptics_service.dart',
    snippet: r'''
  @override
  Future<Result<void>> feedback(HapticFeedbackKind kind) => guard(() async {
    switch (kind) {
      case HapticFeedbackKind.vibrate:
        await HapticFeedback.vibrate();
      case HapticFeedbackKind.mediumImpact:
        await HapticFeedback.mediumImpact();
      case HapticFeedbackKind.selectionClick:
        await HapticFeedback.selectionClick();
    }''',
    summaryLabel: 'Código que dispara retroalimentación háptica nativa con HapticFeedback',
    relatedDemo: ComponentId.haptics,
  ),
  CodeInsight(
    id: 'storage',
    sourcePath: 'lib/features/storage/data/real_storage_service.dart',
    snippet: r'''
  Future<File> _file(String name) async {
    final dir = await _directoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }''',
    summaryLabel: 'Código que resuelve rutas dentro del sandbox privado provisto por path_provider',
    relatedDemo: ComponentId.storage,
  ),
  CodeInsight(
    id: 'multi_touch',
    sourcePath: 'lib/features/multi_touch/presentation/view/multitouch_view.dart',
    snippet: r'''
              child: Listener(
                onPointerDown: (_) => cubit.pointerDown(),
                onPointerMove: (_) => cubit.pointerMove(),
                onPointerUp: (_) => cubit.pointerUp(),
                onPointerCancel: (_) => cubit.pointerCancel(),''',
    summaryLabel: 'Código que captura eventos crudos multi-touch mediante Listener sin arena de gestos',
    relatedDemo: ComponentId.multiTouch,
  ),
  CodeInsight(
    id: 'input_peripherals',
    sourcePath: 'lib/features/input_peripherals/presentation/view/input_peripherals_view.dart',
    snippet: r'''
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerHover: (e) => cubit.pointerEvent(
                      position: e.localPosition,
                      kind: e.kind,''',
    summaryLabel: 'Código que inspecciona punteros HID (ratón, trackpad y stylus) mediante Listener',
    relatedDemo: ComponentId.inputPeripherals,
  ),
  CodeInsight(
    id: 'platform_channels',
    sourcePath: 'lib/features/platform_channels/data/device_info_channel.dart',
    snippet: r'''
      final dto = await _fetch().timeout(timeout);
      return DeviceInfo.fromMap({
        'model': dto.model,
        'osVersion': dto.osVersion,
        'manufacturer': dto.manufacturer,
      });''',
    summaryLabel: 'Código que consulta la API nativa tipada con Pigeon y transforma el DTO en DeviceInfo',
    relatedDemo: ComponentId.platformChannels,
  ),
  CodeInsight(
    id: 'platform_views',
    sourcePath: 'lib/features/platform_views/presentation/native_view.dart',
    snippet: r'''
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      child = UiKitView(
        viewType: kNativeViewType,
        creationParams: _params,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,''',
    summaryLabel: 'Código que incrusta una vista nativa UiKitView/AndroidView en el árbol de Flutter',
    relatedDemo: ComponentId.platformViews,
  ),
  CodeInsight(
    id: 'ffi',
    sourcePath: 'lib/features/ffi/data/fibonacci_native_io.dart',
    snippet: r'''
    final bindings = FibonacciBindings(lib);
    // Verifica que el símbolo exista al inicializar los bindings.
    bindings.fib(0);
    return bindings.fib;''',
    summaryLabel: 'Código que inicializa los bindings tipados de ffigen sobre la biblioteca C nativa libfibonacci',
    relatedDemo: ComponentId.ffi,
  ),
];

/// Fragmento de [demo], o `null` si aún no tiene.
CodeInsight? codeInsightFor(ComponentId demo) {
  for (final insight in kCodeInsights) {
    if (insight.relatedDemo == demo) return insight;
  }
  return null;
}
