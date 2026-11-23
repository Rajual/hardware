import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/lifecycle_coordinator.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_camera_service.dart';
import 'domain/camera_service.dart';
import 'presentation/bloc/camera_bloc.dart';
import 'presentation/view/camera_view.dart';
import 'theory/camera_theory.dart';

export 'data/real_camera_service.dart';
export 'domain/camera_service.dart';
export 'presentation/bloc/camera_bloc.dart';
export 'presentation/view/camera_view.dart';
export 'theory/camera_theory.dart';

const cameraFeature = FeatureManifest(
  id: ComponentId.camera,
  featureId: 'camera',
  card: FeatureCard(
    title: 'Cámara',
    subtitle: 'Fotos, video, zoom y flash',
    icon: Icons.photo_camera,
    category: 'Multimedia',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.available,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.unsupported,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [cameraTheoryTopic, permissionFlowTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<CameraService>(RealCameraService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<CameraBloc>(
    create: (_) => CameraBloc(service: locator<CameraService>()),
    child: CameraView(
      gateway: locator<PermissionGateway>(),
      previewBuilder: (ctx) =>
          (locator<CameraService>() as RealCameraService).buildPreview(ctx),
      onOpenTheory: () => unawaited(context.push(theoryPath('camera'))),
      coordinator: coordinator,
    ),
  );
}
