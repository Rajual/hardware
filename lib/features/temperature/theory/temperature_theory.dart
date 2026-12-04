import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic temperatureTheory = TheoryTopic(
  id: 'temperature',
  title: 'Temperatura: dart:ffi vs MethodChannel',
  summary:
      'La gestión térmica protege el procesador y la batería frente al sobrecalentamiento '
      'y evita el throttling sostenido. Este módulo separa explícitamente tres implementaciones '
      'sin dependencias externas: TemperatureFfiDataSource (llamada C síncrona con dart:ffi sobre '
      '/sys/class/thermal en Linux), TemperatureChannelDataSource (mensajería asíncrona '
      'MethodChannel hacia BatteryManager en Android y ProcessInfo en iOS/macOS) y '
      'TemperatureWebDataSource (W3C Compute Pressure API en navegador).',
  codeSnippet: '''    final sw = Stopwatch()..start();
    final celsius = _reader();
    sw.stop();

    if (celsius == null || !celsius.isFinite || celsius <= -50) {
      return left(
        const UnsupportedFailure(
          'dart:ffi requiere libtemperature.so (Linux) o temperature.dll (Windows) enlazada.',
        ),
      );
    }''',
  relatedDemo: ComponentId.temperature,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Ninguna dependencia externa (solo dart:ffi y MethodChannel)',
    androidConfig: 'MethodChannel: MainActivity.kt -> TemperatureRegistrar.kt (BatteryManager + PowerManager).',
    iosConfig: 'MethodChannel: AppDelegate.swift -> TemperatureRegistrar.swift (ProcessInfo.thermalState).',
    desktopOrWebNotes:
        'Linux usa dart:ffi directo a libtemperature.so (temperature.c); macOS usa MethodChannel; Web usa PressureObserver.',
    keyFiles: [
      'lib/features/temperature/data/temperature_ffi_datasource.dart',
      'lib/features/temperature/data/temperature_channel_datasource.dart',
      'lib/features/temperature/data/temperature_web_datasource.dart',
      'lib/features/temperature/platform/native/temperature.c',
    ],
  ),
);

const CodeInsight temperatureCodeInsight = CodeInsight(
  id: 'temperature',
  sourcePath: 'lib/features/temperature/data/temperature_ffi_datasource.dart',
  snippet: '''    final sw = Stopwatch()..start();
    final celsius = _reader();
    if (celsius != null && celsius.isFinite && celsius > -50) {
      sw.stop();
      return right(
        TemperatureSample(
          celsius: celsius,
          thermalState: classifyTemperatureCelsius(celsius),
          source: TemperatureSource.thermalZoneFfi,
          latencyMicros: sw.elapsedMicroseconds,
          timestamp: DateTime.now(),
        ),
      );
    }''',
  summaryLabel:
      'DataSource FFI síncrono con medición de latencia en microsegundos',
  relatedDemo: ComponentId.temperature,
);
