import 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';
import '../../domain/light_sensor_service.dart';

export 'package:hardware/core/sensor/bloc/sensor_stream_bloc.dart';

/// BLoC de la demo del sensor de luz, en lux.
class LightBloc extends SensorStreamBloc<double> {
  LightBloc({
    required LightSensorService service,
    super.limiter,
    DateTime Function()? clock,
  }) : super(
         watch: (_) => service.watch(),
         timeOf: (_) => (clock ?? DateTime.now)(),
       );
}
