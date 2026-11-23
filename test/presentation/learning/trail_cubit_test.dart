import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/features/gps/presentation/bloc/trail_cubit.dart';

void main() {
  group('TrailCubit', () {
    test('desactivado por defecto y no registra puntos', () {
      final cubit = TrailCubit();
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 5);
      expect(cubit.state.enabled, isFalse);
      expect(cubit.state.points, isEmpty);
      cubit.close();
    });

    test('primer punto en el origen y siguientes en metros relativos', () {
      final cubit = TrailCubit()..enable();
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 5);
      cubit.addFix(latitude: 4.6001, longitude: -74.0, accuracy: 5);
      final pts = cubit.state.points;
      expect(pts, hasLength(2));
      expect(pts.first.x, 0);
      expect(pts.first.y, 0);
      expect(pts.last.y, closeTo(11.1, 0.5));
      cubit.close();
    });

    test('descarta fixes imprecisos', () {
      final cubit = TrailCubit()..enable();
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 100);
      expect(cubit.state.points, isEmpty);
      cubit.close();
    });

    test('clear y disable eliminan los puntos', () {
      final cubit = TrailCubit()..enable();
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 5);
      cubit.clear();
      expect(cubit.state.points, isEmpty);
      expect(cubit.state.enabled, isTrue);
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 5);
      cubit.disable();
      expect(cubit.state.enabled, isFalse);
      expect(cubit.state.points, isEmpty);
      cubit.close();
    });

    test('clearAllLive vacía los rastros abiertos', () {
      final cubit = TrailCubit()..enable();
      cubit.addFix(latitude: 4.6, longitude: -74.0, accuracy: 5);
      expect(TrailCubit.clearAllLive(), 1);
      expect(cubit.state.points, isEmpty);
      cubit.close();
      expect(TrailCubit.clearAllLive(), 0);
    });
  });
}
