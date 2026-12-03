import 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
import '../../domain/gyroscope_service.dart';

export 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
export '../../domain/gyroscope_service.dart';

/// BLoC de la demo de gyroscope.
class GyroscopeBloc extends SensorStreamBloc<GyroscopeSample> {
  GyroscopeBloc({required GyroscopeService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(GyroscopeSample s) => s.at;
}
