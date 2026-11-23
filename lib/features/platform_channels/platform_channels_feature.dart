import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/device_info_channel.dart';
import 'data/jni_device_info_reader.dart';
import 'data/native_ticker_channel.dart';
import 'domain/device_info_channel.dart';
import 'domain/native_ticker_channel.dart';
import 'presentation/bloc/platform_channels_cubit.dart';
import 'presentation/view/platform_channels_view.dart';
import 'theory/platform_channels_theory.dart';

export 'data/device_info_channel.dart';
export 'data/native_ticker_channel.dart';
export 'domain/device_info.dart';
export 'domain/device_info_channel.dart';
export 'domain/native_ticker_channel.dart';
export 'presentation/bloc/platform_channels_cubit.dart';
export 'presentation/view/platform_channels_view.dart';
export 'theory/platform_channels_theory.dart';

const platformChannelsFeature = FeatureManifest(
  id: ComponentId.platformChannels,
  featureId: 'platform_channels',
  card: FeatureCard(
    title: 'Platform Channels',
    subtitle: 'MethodChannel y EventChannel tipados con Pigeon',
    icon: Icons.swap_horiz,
    category: 'Nativo',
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
  theoryTopics: [platformChannelsTheoryTopic, federatedPluginsTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<DeviceInfoChannel>(RealDeviceInfoChannel.new);
  context.addLazy<NativeTickerChannel>(RealNativeTickerChannel.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BlocProvider<PlatformChannelsCubit>(
    create: (_) => PlatformChannelsCubit(
      deviceChannel: locator<DeviceInfoChannel>(),
      tickerChannel: locator<NativeTickerChannel>(),
      jniReader: readDeviceInfoViaDirectJni,
    ),
    child: PlatformChannelsView(
      onOpenTheory: () =>
          unawaited(context.push(theoryPath('platform_channels'))),
    ),
  );
}
