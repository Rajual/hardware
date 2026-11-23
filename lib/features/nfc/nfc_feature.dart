import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_nfc_service.dart';
import 'domain/nfc_service.dart';
import 'presentation/bloc/nfc_bloc.dart';
import 'presentation/view/nfc_view.dart';
import 'theory/nfc_theory.dart';

export 'data/real_nfc_service.dart';
export 'domain/nfc_service.dart';
export 'presentation/bloc/nfc_bloc.dart';
export 'presentation/view/nfc_view.dart';
export 'theory/nfc_theory.dart';

/// Manifiesto del feature de NFC.
const nfcFeature = FeatureManifest(
  id: ComponentId.nfc,
  featureId: 'nfc',
  card: FeatureCard(
    title: 'NFC',
    subtitle: 'Lectura y escritura de etiquetas NDEF',
    icon: Icons.nfc,
    category: 'Conectividad',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.unsupported,
    AppPlatform.windows: Availability.unsupported,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [nfcTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<NfcService>(RealNfcService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return NfcView(
    createBloc: () => NfcBloc(service: locator<NfcService>()),
    permissionGateway: locator<PermissionGateway>(),
    onOpenTheory: () => unawaited(context.push(theoryPath('nfc'))),
  );
}
