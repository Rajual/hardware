import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/temperature/data/temperature_channel_datasource.dart';
import 'package:hardware/features/temperature/domain/temperature_sample.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('hardware/temperature');

  tearDown(() {
    // Limpiamos el simulador del buzón al terminar cada prueba.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('Ejemplo 2: Testing de MethodChannel (hardware/temperature)', () {
    test('parsea temperatura y estado térmico desde el canal nativo simulado', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'readTemperature');
            return <String, dynamic>{
              'celsius': 36.5,
              'thermalState': 'nominal',
              'source': 'battery',
            };
          });

      final ds = TemperatureChannelDataSource(channel: channel);
      final result = await ds.read();

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('No se esperaba fallo: $l'),
        (sample) {
          expect(sample.celsius, 36.5);
          expect(sample.thermalState, DeviceThermalState.nominal);
          expect(sample.source, TemperatureSource.batterySensor);
          expect(sample.latencyMicros, isNotNull);
        },
      );
    });

    test('maneja PlatformException del sistema operativo sin lanzar excepción', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            throw PlatformException(code: 'UNAVAILABLE', message: 'Sensor ocupado');
          });

      final ds = TemperatureChannelDataSource(channel: channel);
      final result = await ds.read();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<HardwareFailure>()),
        (_) => fail('Se esperaba un fallo tipado'),
      );
    });
  });
}
