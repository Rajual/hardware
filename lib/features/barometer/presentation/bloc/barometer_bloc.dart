import 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
import '../../domain/barometer_service.dart';

export 'package:hardware/core/sensor_stream/sensor_stream_bloc.dart';
export '../../domain/barometer_service.dart';

/// BLoC de la demo de barometer (Req. 7.1, 7.2, 7.8, 7.12, 13.5, 13.6).
class BarometerBloc extends SensorStreamBloc<BarometerSample> {
  BarometerBloc({required BarometerService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(BarometerSample s) => s.at;
}
