import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/deletion_report.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/audio_temp_files.dart';
import 'data/real_audio_player_service.dart';
import 'data/real_audio_recorder_service.dart';
import 'domain/audio_player_service.dart';
import 'domain/audio_recorder_service.dart';
import 'presentation/view/audio_view.dart';
import 'theory/audio_theory.dart';

export 'data/audio_temp_files.dart';
export 'data/real_audio_player_service.dart';
export 'data/real_audio_recorder_service.dart';
export 'domain/audio_player_service.dart';
export 'domain/audio_recorder_service.dart';
export 'presentation/bloc/audio_bloc.dart';
export 'presentation/view/audio_view.dart';
export 'theory/audio_theory.dart';

const audioFeature = FeatureManifest(
  id: ComponentId.audio,
  featureId: 'audio',
  card: FeatureCard(
    title: 'Audio',
    subtitle: 'Grabación y reproducción con control de nivel',
    icon: Icons.mic,
    category: 'Multimedia',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.available,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.available,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [audioTheoryTopic],
  permissions: [],
  dataDeleter: _deleteAudioData,
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<AudioRecorderService>(RealAudioRecorderService.new);
  context.addLazy<AudioPlayerService>(RealAudioPlayerService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return AudioDemoPage(
    recorder: locator<AudioRecorderService>(),
    player: locator<AudioPlayerService>(),
    gateway: locator<PermissionGateway>(),
    deleteFiles: deleteAudioFiles,
    onOpenTheory: () => unawaited(context.push(theoryPath('audio'))),
  );
}

Future<DeletionReport> _deleteAudioData(GetIt locator) async {
  return deleteAudioFiles(const []);
}
