import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

sealed class SensorStreamEvent extends Equatable {
  const SensorStreamEvent();

  @override
  List<Object?> get props => [];
}

/// Eventos que controlan la suscripción (se procesan con `restartable`).
sealed class SensorSubscriptionEvent extends SensorStreamEvent {
  const SensorSubscriptionEvent();
}

/// La demo se abre: suscribe con la frecuencia por defecto.
final class SensorStarted extends SensorSubscriptionEvent {
  const SensorStarted();
}

/// El usuario cambia la frecuencia de muestreo.
final class SensorRateChanged extends SensorSubscriptionEvent {
  const SensorRateChanged(this.rate);
  final SamplingRate rate;

  @override
  List<Object?> get props => [rate];
}

/// Botón de reintento.
final class SensorRetryRequested extends SensorSubscriptionEvent {
  const SensorRetryRequested();
}

/// La app pasa a segundo plano.
final class SensorPaused extends SensorSubscriptionEvent {
  const SensorPaused();
}

/// La app vuelve a primer plano.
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
