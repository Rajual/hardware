import 'package:equatable/equatable.dart';

sealed class NfcEvent extends Equatable {
  const NfcEvent();
  @override
  List<Object?> get props => const [];
}

final class NfcStarted extends NfcEvent {
  const NfcStarted();
}

final class NfcTextChanged extends NfcEvent {
  const NfcTextChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

final class NfcReadRequested extends NfcEvent {
  const NfcReadRequested();
}

final class NfcWriteRequested extends NfcEvent {
  const NfcWriteRequested();
}

final class NfcCancelRequested extends NfcEvent {
  const NfcCancelRequested();
}
