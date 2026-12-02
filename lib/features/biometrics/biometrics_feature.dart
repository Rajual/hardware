import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

import 'data/real_biometric_service.dart';
import 'domain/biometric_service.dart';
import 'presentation/bloc/biometric_bloc.dart';
import 'presentation/view/biometric_view.dart';
import 'theory/biometric_theory.dart';

export 'data/biometric_error_mapper.dart';
export 'data/real_biometric_service.dart';
export 'domain/biometric_capability.dart';
export 'domain/biometric_service.dart';
export 'presentation/bloc/biometric_bloc.dart';
export 'presentation/view/biometric_view.dart';
export 'theory/biometric_theory.dart';

const biometricsFeature = FeatureManifest(
  id: ComponentId.biometrics,
  featureId: 'biometrics',
  card: FeatureCard(
    title: 'Biometría',
    subtitle: 'Huella dactilar, Face ID y autenticación segura',
    icon: Icons.fingerprint,
    category: 'Seguridad',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [biometricTheoryTopic],
  codeInsights: [biometricsCodeInsight],
  permissions: [
    PermissionRequirement(
      label: 'Biometría',
      permission: AppPermission.biometrics,
    ),
  ],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<BiometricService>(RealBiometricService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BlocProvider<BiometricBloc>(
    create: (_) => BiometricBloc(service: locator<BiometricService>())
      ..add(const BiometricStarted()),
    child: BiometricView(
      onOpenTheory: () => unawaited(context.push(theoryPath('biometrics'))),
    ),
  );
}
