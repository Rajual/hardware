import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// Resultado de una operación de hardware: fallo tipado o valor.
typedef Result<T> = Either<HardwareFailure, T>;

/// Fallo tipado de hardware. Ningún servicio propaga excepciones.
sealed class HardwareFailure extends Equatable {
  const HardwareFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class PermissionFailure extends HardwareFailure {
  const PermissionFailure(super.message);
}

/// Sin sensor o `MissingPluginException`.
final class UnsupportedFailure extends HardwareFailure {
  const UnsupportedFailure(super.message);
}

final class TimeoutFailure extends HardwareFailure {
  const TimeoutFailure(super.message);
}

final class CancelledFailure extends HardwareFailure {
  const CancelledFailure(super.message);
}

final class LockedOutFailure extends HardwareFailure {
  const LockedOutFailure(super.message, {required this.permanent});

  final bool permanent;

  @override
  List<Object?> get props => [message, permanent];
}

final class NotEnrolledFailure extends HardwareFailure {
  const NotEnrolledFailure(super.message);
}

final class DeviceBusyFailure extends HardwareFailure {
  const DeviceBusyFailure(super.message);
}

final class IoFailure extends HardwareFailure {
  const IoFailure(super.message);
}

final class UnknownFailure extends HardwareFailure {
  const UnknownFailure(super.message);
}
