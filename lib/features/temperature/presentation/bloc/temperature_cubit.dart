import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/temperature_service.dart';
import 'temperature_state.dart';

export 'temperature_state.dart';

/// Cubit para consultar la temperatura eligiendo mecanismo (Auto, FFI o Channel).
class TemperatureCubit extends Cubit<TemperatureState> {
  TemperatureCubit({required TemperatureService service})
    : _service = service,
      super(const TemperatureState());

  final TemperatureService _service;

  Future<void> selectMechanism(TemperatureMechanism mechanism) async {
    emit(state.copyWith(mechanism: mechanism, clearFailure: true));
    await refresh();
  }

  Future<void> refresh() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    final res = switch (state.mechanism) {
      TemperatureMechanism.auto => await _service.read(),
      TemperatureMechanism.ffi => await _service.readViaFfi(),
      TemperatureMechanism.channel => await _service.readViaChannel(),
    };
    res.fold(
      (f) => emit(
        state.copyWith(loading: false, clearSample: true, failure: f),
      ),
      (s) => emit(
        state.copyWith(loading: false, sample: s, clearFailure: true),
      ),
    );
  }
}
