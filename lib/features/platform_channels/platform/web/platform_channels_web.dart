import 'dart:async';
import 'dart:js_interop';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/device_info.dart';
import '../../domain/device_info_channel.dart';
import '../../domain/native_ticker_channel.dart';

@JS('navigator.userAgent')
external String get _userAgent;

@JS('navigator.platform')
external String get _navigatorPlatform;

@JS('navigator.vendor')
external String get _vendor;

/// Implementación Web de [DeviceInfoChannel] usando la API real del navegador.
class RealDeviceInfoChannel implements DeviceInfoChannel {
  const RealDeviceInfoChannel();

  @override
  Future<Result<DeviceInfo>> getDeviceInfo() async {
    final platform = _navigatorPlatform.trim();
    final vendor = _vendor.trim();
    final ua = _userAgent.trim();
    return right(
      DeviceInfo(
        model: platform.isEmpty ? 'Navegador Web' : platform,
        osVersion: ua.isEmpty ? 'Web' : ua,
        manufacturer: vendor.isEmpty ? 'Web Engine' : vendor,
      ),
    );
  }
}

/// Implementación Web de [NativeTickerChannel] con temporizador del navegador.
class RealNativeTickerChannel implements NativeTickerChannel {
  const RealNativeTickerChannel();

  @override
  Stream<Result<int>> ticks() {
    late StreamController<Result<int>> controller;
    Timer? timer;
    var count = 0;

    controller = StreamController<Result<int>>(
      onListen: () {
        timer = Timer.periodic(const Duration(seconds: 1), (_) {
          count += 1;
          if (!controller.isClosed) controller.add(right(count));
        });
      },
      onCancel: () async {
        timer?.cancel();
        timer = null;
      },
    );

    return controller.stream;
  }
}
