import 'package:equatable/equatable.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

sealed class SensorStreamEvent extends Equatable {
  const SensorStreamEvent();

  @override
  List<Object?> get props => [];
}

/// Eventos que controlan la suscripción (se procesan con `restartable()`).
sealed class SensorSubscriptionEvent extends SensorStreamEvent {
  const SensorSubscriptionEvent();
}

/// La demo se abre: suscribe con la frecuencia por defecto (Req. 7.1).
final class SensorStarted extends SensorSubscriptionEvent {
  const SensorStarted();
}

/// El usuario cambia la frecuencia de muestreo (Req. 7.2).
final class SensorRateChanged extends SensorSubscriptionEvent {
  const SensorRateChanged(this.rate);
  final SamplingRate rate;

  @override
  List<Object?> get props => [rate];
}

/// Botón de reintento (Req. 7.12).
final class SensorRetryRequested extends SensorSubscriptionEvent {
  const SensorRetryRequested();
}

/// La app pasa a segundo plano (Req. 13.2).
final class SensorPaused extends SensorSubscriptionEvent {
  const SensorPaused();
}

/// La app vuelve a primer plano (Req. 13.3).
final class SensorResumed extends SensorSubscriptionEvent {
  const SensorResumed();
}

final class SensorSampleReceived<T> extends SensorStreamEvent {
  const SensorSampleReceived(this.sample);
  final T sample;

  @override
  List<Object?> get props => [sample];
}

final class SensorErrorReceived extends SensorStreamEvent {
  const SensorErrorReceived(this.failure);
  final HardwareFailure failure;

  @override
  List<Object?> get props => [failure];
}
