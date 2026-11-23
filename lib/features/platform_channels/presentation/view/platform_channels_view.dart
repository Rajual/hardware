import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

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

/// Vista de Platform Channels (Req. 11.1-11.5, 11.12, Stitch Feature 19).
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
              DsSectionCard(
                eyebrow: 'PUENTE ASÍNCRONO • METHODCHANNEL',
                title: PlatformChannelsViewStrings.device,
                trailing: DsBadge(
                  label: info != null ? 'Sincronizado' : 'En espera',
                  tone: info != null ? DsTone.success : DsTone.neutral,
                  showDot: true,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        '${PlatformChannelsViewStrings.manufacturer}: ${info.manufacturer}',
                        style: body,
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (state.deviceError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          state.deviceError!,
                          key: const Key('platform_channels_device_error'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: kMinFontSize,
                          ),
                        ),
                      ),
                    ElevatedButton(
                      key: const Key('platform_channels_fetch'),
                      style: ElevatedButton.styleFrom(minimumSize: _minTarget),
                      onPressed: state.loading ? null : cubit.fetchDeviceInfo,
                      child: Text(
                        state.deviceError != null
                            ? PlatformChannelsViewStrings.retry
                            : PlatformChannelsViewStrings.load,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsSectionCard(
                eyebrow: 'FLUJO CONTINUO • EVENTCHANNEL',
                title: PlatformChannelsViewStrings.ticker,
                trailing: DsBadge(
                  label: state.listening ? 'Streaming' : 'Inactivo',
                  tone: state.listening ? DsTone.info : DsTone.neutral,
                  showDot: true,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.lastTick != null
                          ? PlatformChannelsViewStrings.tick(state.lastTick!)
                          : PlatformChannelsViewStrings.noTicks,
                      key: const Key('platform_channels_ticker_value'),
                      style: body.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: DsTypography.tabularFigures,
                      ),
                    ),
                    if (state.tickError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          state.tickError!,
                          key: const Key('platform_channels_tick_error'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: kMinFontSize,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          key: const Key('platform_channels_ticker_start'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: _minTarget,
                          ),
                          onPressed: state.listening ? null : cubit.startTicker,
                          child: const Text(PlatformChannelsViewStrings.start),
                        ),
                        OutlinedButton(
                          key: const Key('platform_channels_ticker_stop'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: _minTarget,
                          ),
                          onPressed: state.listening ? cubit.stopTicker : null,
                          child: const Text(PlatformChannelsViewStrings.stop),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsMissionChecklistCard(
                title: 'Reto Puente Nativo',
                missions: [
                  DsMissionItem(
                    title: '1. Invocar MethodChannel nativo',
                    subtitle: 'Consulta el modelo y sistema operativo del móvil.',
                    done: info != null,
                  ),
                  DsMissionItem(
                    title: '2. Abrir flujo EventChannel',
                    subtitle: 'Inicia la suscripción al contador nativo.',
                    done: state.listening || state.lastTick != null,
                  ),
                  DsMissionItem(
                    title: '3. Recibir ≥ 3 emisiones del kernel',
                    subtitle: 'Mantén el stream abierto hasta superar 3 ticks.',
                    done: (state.lastTick ?? 0) >= 3,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const FederatedPluginsCard(),
            ],
          ),
        );
      },
    );
  }
}
