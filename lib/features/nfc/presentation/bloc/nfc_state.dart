import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/nfc_service.dart';

enum NfcActivity { idle, reading, writing }

class NfcState extends Equatable {
  const NfcState({
    this.available,
    this.disabled = false,
    this.activity = NfcActivity.idle,
    this.tag,
    this.text = '',
    this.writeSucceeded = false,
    this.failure,
  });

  /// `null` mientras se consulta.
  final bool? available;
  final bool disabled;
  final NfcActivity activity;
  final NfcTagData? tag;

  /// Texto introducido por el usuario; se conserva ante cualquier fallo.
  final String text;
  final bool writeSucceeded;
  final HardwareFailure? failure;

  bool get busy => activity != NfcActivity.idle;

  NfcState copyWith({
    bool? available,
    bool? disabled,
    NfcActivity? activity,
    NfcTagData? tag,
    bool clearTag = false,
    String? text,
    bool? writeSucceeded,
    HardwareFailure? failure,
    bool clearFailure = false,
  }) => NfcState(
    available: available ?? this.available,
    disabled: disabled ?? this.disabled,
    activity: activity ?? this.activity,
    tag: clearTag ? null : (tag ?? this.tag),
    text: text ?? this.text,
    writeSucceeded: writeSucceeded ?? this.writeSucceeded,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [
    available,
    disabled,
    activity,
    tag?.technology,
    tag?.records,
    text,
    writeSucceeded,
    failure,
  ];
}
