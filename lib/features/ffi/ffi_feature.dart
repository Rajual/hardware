import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/availability_resolver.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_fibonacci_service.dart';
import 'domain/fibonacci_service.dart';
import 'presentation/bloc/ffi_cubit.dart';
import 'presentation/view/ffi_view.dart';
import 'theory/ffi_theory.dart';

export 'data/real_fibonacci_service.dart';
export 'domain/fibonacci_result.dart';
export 'domain/fibonacci_service.dart';
export 'presentation/bloc/ffi_cubit.dart';
export 'presentation/view/ffi_view.dart';
export 'theory/ffi_theory.dart';

const ffiFeature = FeatureManifest(
  id: ComponentId.ffi,
  featureId: 'ffi',
  card: FeatureCard(
    title: 'FFI',
    subtitle: 'Llamadas a bibliotecas C compartidas',
    icon: Icons.memory,
    category: 'Nativo',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.available,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [ffiTheoryTopic, directNativeInteropTheoryTopic],
  permissions: [],
  probe: _probeFfi,
);

Future<HardwareProbeDetail> _probeFfi(GetIt locator) async {
  final service = locator.isRegistered<FibonacciService>()
      ? locator<FibonacciService>()
      : RealFibonacciService();
  final nativeAvailable =
      service is RealFibonacciService ? service.nativeAvailable : true;
  return HardwareProbeDetail(
    outcome: ProbeOutcome.ok,
    hardwareInfo: nativeAvailable
        ? 'Biblioteca C nativa (libfibonacci) cargada'
        : 'Ejecución Dart activa (libfibonacci no enlazada)',
  );
}

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<FibonacciService>(RealFibonacciService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final service = locator<FibonacciService>();
  final real = service is RealFibonacciService
      ? service
      : RealFibonacciService();
  return BlocProvider<FfiCubit>(
    create: (_) => FfiCubit(
      compute: real.computeTimed,
      computeInIsolate: real.computeTimedInIsolate,
      nativeAvailable: real.nativeAvailable,
    ),
    child: FfiView(
      onOpenTheory: () => unawaited(context.push(theoryPath('ffi'))),
    ),
  );
}
