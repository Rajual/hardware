import 'package:hardware/core/foundation/hardware_failure.dart';

/// EventChannel `hardware/ticker`: emite un contador cada 1 s.
abstract interface class NativeTickerChannel {
  Stream<Result<int>> ticks();
}
