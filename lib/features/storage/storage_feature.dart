import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/deletion_report.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_storage_service.dart';
import 'domain/storage_service.dart';
import 'presentation/bloc/storage_bloc.dart';
import 'presentation/view/storage_view.dart';
import 'theory/storage_theory.dart';

export 'data/real_storage_service.dart';
export 'domain/storage_service.dart';
export 'presentation/bloc/storage_bloc.dart';
export 'presentation/view/storage_view.dart';
export 'theory/storage_theory.dart';

const storageFeature = FeatureManifest(
  id: ComponentId.storage,
  featureId: 'storage',
  card: FeatureCard(
    title: 'Almacenamiento',
    subtitle: 'Archivos en documentos y caché temporal',
    icon: Icons.folder,
    category: 'Sistema',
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
  dataDeleter: _deleteData,
  theoryTopics: [storageTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<StorageService>(RealStorageService.documents);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final documents = locator<StorageService>();
  StorageService? temporary;
  return StorageDemoPage(
    serviceFor: (location) => switch (location) {
      StorageLocation.documents => documents,
      StorageLocation.temporary => temporary ??= RealStorageService.temporary(),
    },
    onOpenTheory: () => unawaited(context.push(theoryPath('storage'))),
  );
}

Future<DeletionReport> _deleteData(GetIt locator) {
  return deleteStorageData(locator<StorageService>());
}
