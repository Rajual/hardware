import 'package:equatable/equatable.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

import '../../domain/accel_sample.dart';

sealed class AccelerometerEvent extends Equatable {
  const AccelerometerEvent();

  @override
  List<Object?> get props => [];
}

/// Eventos que controlan la suscripción (se procesan con `restartable()`).
sealed class AccelSubscriptionEvent extends AccelerometerEvent {
  const AccelSubscriptionEvent();
}

/// La demo se abre: suscribe con la frecuencia por defecto (Req. 4.1).
final class AccelStarted extends AccelSubscriptionEvent {
  const AccelStarted();
}

/// El usuario cambia la frecuencia de muestreo (Req. 4.5).
final class AccelRateChanged extends AccelSubscriptionEvent {
  const AccelRateChanged(this.rate);

  final SamplingRate rate;

  @override
  List<Object?> get props => [rate];
}

/// Botón de reintento (Req. 4.8).
final class AccelRetryRequested extends AccelSubscriptionEvent {
  const AccelRetryRequested();
}

/// La app pasa a segundo plano (Req. 13.2).
final class AccelPaused extends AccelSubscriptionEvent {
  const AccelPaused();
}

/// La app vuelve a primer plano (Req. 13.3).
final class AccelResumed extends AccelSubscriptionEvent {
  const AccelResumed();
}

final class AccelSampleReceived extends AccelerometerEvent {
  const AccelSampleReceived(this.sample);

  final AccelSample sample;

  @override
  List<Object?> get props => [sample];
}

final class AccelErrorReceived extends AccelerometerEvent {
  const AccelErrorReceived(this.error);

  final HardwareFailure error;

  @override
  List<Object?> get props => [error];
}
