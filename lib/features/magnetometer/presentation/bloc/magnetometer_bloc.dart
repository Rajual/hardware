import 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
import '../../domain/magnetometer_service.dart';

export 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
export '../../domain/magnetometer_service.dart';

/// BLoC de la demo de magnetometer.
class MagnetometerBloc extends SensorStreamBloc<MagnetometerSample> {
  MagnetometerBloc({required MagnetometerService service, super.limiter})
    : super(watch: service.watch, timeOf: _timeOf);

  static DateTime _timeOf(MagnetometerSample s) => s.at;
}
