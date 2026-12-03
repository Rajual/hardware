import 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
import '../../domain/barometer_service.dart';

export 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
export '../../domain/barometer_service.dart';

/// BLoC de la demo de barometer.
class BarometerBloc extends SensorStreamBloc<BarometerSample> {
  BarometerBloc({required BarometerService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(BarometerSample s) => s.at;
}
