import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/ffi/data/fibonacci_dart.dart';
import 'package:hardware/features/ffi/data/fibonacci_native.dart';
import 'package:hardware/features/temperature/data/temperature_ffi_datasource.dart';
import 'package:hardware/features/temperature/domain/temperature_sample.dart';

void main() {
  group('Ejemplo 4: Testing de dart:ffi (C nativo)', () {
    test('lee °C mediante función C inyectada y clasifica estado térmico', () async {
      final ds = TemperatureFfiDataSource(reader: () => 48.2);

      final result = await ds.read();

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('No se esperaba fallo: $l'),
        (sample) {
          expect(sample.celsius, 48.2);
          expect(sample.thermalState, DeviceThermalState.fair);
          expect(sample.source, TemperatureSource.thermalZoneFfi);
          expect(sample.latencyMicros, isNotNull);
        },
      );
    });

    test('usa respaldo Android NDK (AThermalManager) si sysfs devuelve null', () async {
      final ds = TemperatureFfiDataSource(
        reader: () => null,
        androidThermalStatusReader: () => 3, // THERMAL_STATUS_SEVERE
      );

      final result = await ds.read();

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('No se esperaba fallo: $l'),
        (sample) {
          expect(sample.celsius, isNull);
          expect(sample.thermalState, DeviceThermalState.serious);
        },
      );
    });

    test('devuelve UnsupportedFailure si la librería .so/.dll no está enlazada', () async {
      final ds = TemperatureFfiDataSource(
        reader: () => null,
        androidThermalStatusReader: () => null,
      );

      final result = await ds.read();
      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnsupportedFailure>()),
        (_) => fail('Se esperaba UnsupportedFailure'),
      );
    });

    test('oráculo Dart vs C: si libfibonacci está en el host, coinciden', () {
      final nativeFib = loadNativeFib();
      if (nativeFib == null) return; // En host sin .so compilada se omite.
      expect(nativeFib(10), fibDart(10));
    });
  });
}
