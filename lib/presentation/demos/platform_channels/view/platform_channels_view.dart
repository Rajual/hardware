import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/platform_channels_cubit.dart';
import '../widgets/federated_plugins_card.dart';

abstract final class PlatformChannelsViewStrings {
  static const String title = 'Platform Channels';
  static const String device = 'Información del dispositivo';
  static const String model = 'Modelo';
  static const String os = 'Versión del sistema';
  static const String manufacturer = 'Fabricante';
  static const String retry = 'Reintentar';
  static const String load = 'Leer dispositivo';
  static const String ticker = 'Ticker nativo (EventChannel)';
  static const String start = 'Iniciar';
  static const String stop = 'Detener';
  static const String noTicks = 'Sin valores todavía';
  static String tick(int v) => 'Contador: $v';
}

/// Vista de Platform Channels (Req. 11.1-11.5, 11.12).
/// Requiere un [PlatformChannelsCubit] provisto por un ancestro.
class PlatformChannelsView extends StatelessWidget {
  const PlatformChannelsView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  static const Size _minTarget = Size(48, 48);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlatformChannelsCubit, PlatformChannelsState>(
      builder: (context, state) {
        final cubit = context.read<PlatformChannelsCubit>();
        final textTheme = Theme.of(context).textTheme;
        final info = state.deviceInfo;
        const body = TextStyle(fontSize: kMinFontSize);
        return DemoScaffold(
          title: PlatformChannelsViewStrings.title,
          subscriptionActive: state.listening,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                PlatformChannelsViewStrings.device,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (info != null) ...[
                Text(
                  '${PlatformChannelsViewStrings.model}: ${info.model}',
                  style: body,
                ),
                Text(
                  '${PlatformChannelsViewStrings.os}: ${info.osVersion}',
                  style: body,
                ),
                Text(
                  '${PlatformChannelsViewStrings.manufacturer}: '
                  '${info.manufacturer}',
                  style: body,
                ),
              ],
              if (state.deviceError != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    state.deviceError!,
                    key: const Key('device_error'),
                    style: body.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              if (state.loading)
                const LinearProgressIndicator()
              else
                ElevatedButton(
                  key: const Key('device_load'),
                  style: ElevatedButton.styleFrom(minimumSize: _minTarget),
                  onPressed: cubit.loadDeviceInfo,
                  child: Text(
                    state.deviceError != null
                        ? PlatformChannelsViewStrings.retry
                        : PlatformChannelsViewStrings.load,
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                PlatformChannelsViewStrings.ticker,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  state.lastTick == null
                      ? PlatformChannelsViewStrings.noTicks
                      : PlatformChannelsViewStrings.tick(state.lastTick!),
                  key: const Key('ticker_value'),
                  style: body,
                ),
              ),
              if (state.tickError != null)
                Text(
                  state.tickError!,
                  style: body.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              const SizedBox(height: 8),
              ElevatedButton(
                key: const Key('ticker_toggle'),
                style: ElevatedButton.styleFrom(minimumSize: _minTarget),
                onPressed: state.listening
                    ? cubit.stopTicker
                    : cubit.startTicker,
                child: Text(
                  state.listening
                      ? PlatformChannelsViewStrings.stop
                      : PlatformChannelsViewStrings.start,
                ),
              ),
              const SizedBox(height: 24),
              const FederatedPluginsCard(),
            ],
          ),
        );
      },
    );
  }
}
