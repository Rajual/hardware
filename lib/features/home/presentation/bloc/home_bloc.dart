import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/availability_resolver.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/core/platform/support_matrix.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';

import '../home_strings.dart';

/// Plazo para consultar el permiso de una tarjeta (Req. 1.5).
const Duration kPermissionQueryTimeout = Duration(seconds: 1);

/// Permiso asociado a cada componente; `null` si no requiere ninguno.
AppPermission? permissionFor(ComponentId id) => switch (id) {
  ComponentId.camera => AppPermission.camera,
  ComponentId.biometrics => AppPermission.biometrics,
  ComponentId.gps => AppPermission.locationWhenInUse,
  ComponentId.audio => AppPermission.microphone,
  ComponentId.ble => AppPermission.bluetoothScan,
  ComponentId.nfc => AppPermission.nfc,
  _ => null,
};

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Calcula disponibilidad y permiso de las 21 tarjetas.
final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// Vuelve a consultar (al regresar de una demo o de los ajustes).
final class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}

class HomeState extends Equatable {
  const HomeState({required this.cards, this.loading = false});

  final List<HardwareCardModel> cards;
  final bool loading;

  HomeState copyWith({List<HardwareCardModel>? cards, bool? loading}) =>
      HomeState(cards: cards ?? this.cards, loading: loading ?? this.loading);

  @override
  List<Object?> get props => [cards, loading];
}

/// Calcula la disponibilidad real en el dispositivo (con `resolveAll`, sondas
/// nativas y sondas de feature, 3 s por componente) y el permiso de cada
/// tarjeta (Req. 1.1–1.9, 2.9, 15.10).
///
/// El estado inicial sale de la matriz de soporte, de forma inmediata; cada
/// resultado posterior actualiza solo su parte. Nunca solicita permisos: solo
/// los consulta.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required AppPlatform platform,
    required PermissionGateway permissions,
    Future<void> Function(Map<ComponentId, Availability> availability)?
    onAvailabilityResolved,
    Map<ComponentId, HardwareProbe> probes = const {},
    DeviceHardwareProbe? deviceProbe,
    Map<ComponentId, Future<HardwareProbeDetail> Function()> detailProbes =
        const {},
    Duration resolveTimeout = availabilityTimeout,
    Duration permissionTimeout = kPermissionQueryTimeout,
  }) : _platform = platform,
       _permissions = permissions,
       _onAvailabilityResolved = onAvailabilityResolved,
       _probes = probes,
       _deviceProbe = deviceProbe,
       _detailProbes = detailProbes,
       _availabilityTimeout = resolveTimeout,
       _permissionTimeout = permissionTimeout,
       _availability = _matrixAvailability(platform),
       super(
         HomeState(
           cards: _cards(
             availability: _matrixAvailability(platform),
             permissions: const {},
             errors: const {},
             hardwareInfo: const {},
             blockedReasons: const {},
           ),
         ),
       ) {
    on<HomeEvent>(_onEvent, transformer: restartable());
  }

  final AppPlatform _platform;
  final PermissionGateway _permissions;
  final Future<void> Function(Map<ComponentId, Availability>)?
  _onAvailabilityResolved;
  final Map<ComponentId, HardwareProbe> _probes;
  final DeviceHardwareProbe? _deviceProbe;
  final Map<ComponentId, Future<HardwareProbeDetail> Function()> _detailProbes;
  final Duration _availabilityTimeout;
  final Duration _permissionTimeout;

  Map<ComponentId, Availability> _availability;
  final Map<ComponentId, PermissionState> _permissionStates = {};
  final Map<ComponentId, String> _errors = {};
  final Map<ComponentId, String> _hardwareInfo = {};
  final Map<ComponentId, String> _blockedReasons = {};

  static Map<ComponentId, Availability> _matrixAvailability(
    AppPlatform platform,
  ) => {
    for (final id in ComponentId.values)
      id: supportMatrix[id]?[platform] ?? Availability.unsupported,
  };

  static List<HardwareCardModel> _cards({
    required Map<ComponentId, Availability> availability,
    required Map<ComponentId, PermissionState> permissions,
    required Map<ComponentId, String> errors,
    required Map<ComponentId, String> hardwareInfo,
    required Map<ComponentId, String> blockedReasons,
  }) => [
    for (final id in homeOrder)
      HardwareCardModel(
        id: id,
        name: componentName(id),
        availability: availability[id] ?? Availability.unsupported,
        permission:
            permissions[id] ??
            (permissionFor(id) == null
                ? PermissionState.notRequired
                : PermissionState.denied),
        error: errors[id],
        hardwareInfo: hardwareInfo[id],
        blockedReason: blockedReasons[id],
      ),
  ];

  List<HardwareCardModel> _build() => _cards(
    availability: _availability,
    permissions: _permissionStates,
    errors: _errors,
    hardwareInfo: _hardwareInfo,
    blockedReasons: _blockedReasons,
  );

  void _publish(Emitter<HomeState> emit, {bool? loading}) {
    if (emit.isDone) return;
    emit(state.copyWith(cards: _build(), loading: loading));
  }

  Future<void> _onEvent(HomeEvent event, Emitter<HomeState> emit) async {
    await _load(emit);
  }

  Future<void> _load(Emitter<HomeState> emit) async {
    _publish(emit, loading: true);

    Future<void> resolveAvailability() async {
      final nativeDetails = <ComponentId, HardwareProbeDetail>{};
      final deviceProbe = _deviceProbe;
      if (deviceProbe != null) {
        try {
          nativeDetails.addAll(
            await deviceProbe.probeAll().timeout(_availabilityTimeout),
          );
        } on Object {
          // Si falla la sonda por lote, se continúa con las sondas individuales.
        }
      }

      final effectiveProbes = <ComponentId, HardwareProbe>{..._probes};

      for (final id in ComponentId.values) {
        final nativeDetail = nativeDetails[id];
        final detailBuilder = _detailProbes[id];
        if (nativeDetail == null && detailBuilder == null) continue;

        final explicitProbe = _probes[id];
        effectiveProbes[id] = () async {
          var outcome = ProbeOutcome.ok;
          String? info = nativeDetail?.hardwareInfo;
          String? reason = nativeDetail?.reason;

          if (nativeDetail != null &&
              nativeDetail.outcome != ProbeOutcome.ok) {
            outcome = nativeDetail.outcome;
          }

          if (detailBuilder != null) {
            try {
              final featureDetail = await detailBuilder().timeout(
                _availabilityTimeout,
              );
              if (featureDetail.hardwareInfo != null) {
                info = featureDetail.hardwareInfo;
              }
              if (featureDetail.outcome != ProbeOutcome.ok) {
                outcome = featureDetail.outcome;
                reason = featureDetail.reason ?? reason;
              }
            } on TimeoutException {
              outcome = ProbeOutcome.timedOut;
            } on Object {
              outcome = ProbeOutcome.threw;
            }
          }

          if (explicitProbe != null) {
            final explicitOutcome = await explicitProbe();
            if (explicitOutcome != ProbeOutcome.ok) {
              outcome = explicitOutcome;
            }
          }

          if (info != null) {
            _hardwareInfo[id] = info;
          } else {
            _hardwareInfo.remove(id);
          }

          if (outcome != ProbeOutcome.ok && reason != null) {
            _blockedReasons[id] = reason;
          } else {
            _blockedReasons.remove(id);
          }

          return outcome;
        };
      }

      final map = await resolveAll(
        platform: _platform,
        probes: effectiveProbes,
        timeout: _availabilityTimeout,
      );
      if (emit.isDone) return;
      _availability = map;
      try {
        await _onAvailabilityResolved?.call(map);
      } on Object catch (_) {
        // Un fallo al re-registrar no debe ocultar la disponibilidad.
      }
      _publish(emit);
    }

    Future<void> queryPermission(ComponentId id, AppPermission p) async {
      try {
        _permissionStates[id] = await _permissions
            .status(p)
            .timeout(_permissionTimeout);
        _errors.remove(id);
      } on Object catch (_) {
        _errors[id] = HomeStrings.permissionError;
      }
      _publish(emit);
    }

    await Future.wait([
      resolveAvailability(),
      for (final id in ComponentId.values)
        if (permissionFor(id) case final p?) queryPermission(id, p),
    ]);
    _publish(emit, loading: false);
  }
}
