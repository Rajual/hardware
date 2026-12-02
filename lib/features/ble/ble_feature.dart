import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

import 'data/real_ble_service.dart';
import 'domain/ble_service.dart';
import 'presentation/bloc/ble_bloc.dart';
import 'presentation/view/ble_view.dart';
import 'theory/ble_theory.dart';

export 'data/real_ble_service.dart';
export 'domain/ble_service.dart';
export 'presentation/bloc/ble_bloc.dart';
export 'presentation/view/ble_view.dart';
export 'theory/ble_theory.dart';

/// Manifiesto del feature de Bluetooth Low Energy (BLE).
const bleFeature = FeatureManifest(
  id: ComponentId.ble,
  featureId: 'ble',
  card: FeatureCard(
    title: 'Bluetooth LE',
    subtitle: 'Escaneo y conexión con periféricos BLE',
    icon: Icons.bluetooth,
    category: 'Conectividad',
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
  theoryTopics: [bleTheoryTopic],
  codeInsights: [bleCodeInsight],
  permissions: [
    PermissionRequirement(
      label: 'Bluetooth (escaneo)',
      permission: AppPermission.bluetoothScan,
    ),
    PermissionRequirement(
      label: 'Bluetooth (conexión)',
      permission: AppPermission.bluetoothConnect,
    ),
  ],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<BleService>(RealBleService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BleView(
    createBloc: () => BleBloc(service: locator<BleService>()),
    permissionGateway: locator<PermissionGateway>(),
    onOpenTheory: () => unawaited(context.push(theoryPath('ble'))),
  );
}
