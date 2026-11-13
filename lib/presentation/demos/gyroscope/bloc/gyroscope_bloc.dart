import '../../../../domain/services/gyroscope_service.dart';
import '../../sensor_stream/bloc/sensor_stream_bloc.dart';

export '../../sensor_stream/bloc/sensor_stream_bloc.dart';

/// BLoC de la demo de gyroscope (Req. 7.1, 7.2, 7.8, 7.12, 13.5, 13.6).
class GyroscopeBloc extends SensorStreamBloc<GyroscopeSample> {
  GyroscopeBloc({required GyroscopeService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(GyroscopeSample s) => s.at;
}
