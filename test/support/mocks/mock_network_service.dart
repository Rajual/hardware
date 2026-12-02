import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/connectivity/domain/network_service.dart';

/// Doble de prueba para la demo de red (no se usa en producción): alterna
/// entre Wi-Fi y sin conexión.
class MockNetworkService implements NetworkService {
  MockNetworkService({
    this.interval = const Duration(seconds: 3),
    this.initial = const NetworkInfo(
      kinds: {NetworkKind.wifi},
      ssid: 'RedSimulada',
      ipAddress: '192.0.2.10',
    ),
  });

  final Duration interval;
  final NetworkInfo initial;

  static const NetworkInfo _offline = NetworkInfo(kinds: {NetworkKind.none});

  @override
  Future<Result<NetworkInfo>> current() async => right(initial);

  @override
  Stream<Result<NetworkInfo>> watch() {
    // El temporizador se crea al escuchar y se cancela al cancelar la
    // suscripción, sin dejar temporizadores pendientes tras el dispose.
    late final StreamController<Result<NetworkInfo>> controller;
    Timer? timer;
    var online = true;
    controller = StreamController<Result<NetworkInfo>>(
      onListen: () {
        timer = Timer.periodic(interval, (_) {
          online = !online;
          if (!controller.isClosed) {
            controller.add(right(online ? initial : _offline));
          }
        });
      },
      onCancel: () {
        timer?.cancel();
        timer = null;
      },
    );
    return controller.stream;
  }
}
