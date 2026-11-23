import 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
import '../../domain/gyroscope_service.dart';

export 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
export '../../domain/gyroscope_service.dart';

/// BLoC de la demo de gyroscope (Req. 7.1, 7.2, 7.8, 7.12, 13.5, 13.6).
class GyroscopeBloc extends SensorStreamBloc<GyroscopeSample> {
  GyroscopeBloc({required GyroscopeService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(GyroscopeSample s) => s.at;
}
