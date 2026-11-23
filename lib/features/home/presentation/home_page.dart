import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';
import 'package:hardware/features/home/domain/layout.dart';

import 'bloc/home_bloc.dart';
import 'home_strings.dart';
import 'widgets/hardware_card.dart';

/// Menú principal con las 21 tarjetas (Req. 1.1–1.9, 15.10, 17.10).
///
/// Requiere un [HomeBloc] provisto por un ancestro.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.contrast,
    required this.onOpenDemo,
    required this.onOpenTheory,
    required this.onOpenPermissions,
    super.key,
  });

  final HighContrastController contrast;
  final Future<void> Function(ComponentId id) onOpenDemo;
  final VoidCallback onOpenTheory;
  final VoidCallback onOpenPermissions;

  Future<void> _open(BuildContext context, HardwareCardModel card) async {
    final reason = demoBlockedReason(card.availability);
    if (reason != null) {
      final detail = card.blockedReason ?? reason;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${card.name}: $detail',
              style: const TextStyle(fontSize: kMinFontSize),
            ),
          ),
        );
      return;
    }
    final bloc = context.read<HomeBloc>();
    await onOpenDemo(card.id);
    if (!bloc.isClosed) bloc.add(const HomeRefreshRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final availableCount = state.cards
            .where((c) => canOpenDemo(c.availability))
            .length;
        return DsCatalogTemplate(
          title: HomeStrings.title,
          loading: state.loading,
          loadingSemanticsLabel: HomeStrings.loading,
          wideBuilder: (w) => layoutFor(w) == LayoutKind.wide,
          header: DsDeviceSummaryHeader(
            eyebrow: 'Laboratorio de sensores nativos',
            subtitle:
                'Instrumentación de hardware, telemetría y diagnósticos en tiempo real.',
            summaryText: HomeStrings.hardwareSummary(
              availableCount,
              state.cards.length,
            ),
            summaryKey: const Key('hardware_summary_label'),
            notice:
                !supportsKeyboardNavigation(
                  isWeb: kIsWeb,
                  platform: defaultTargetPlatform,
                )
                ? Semantics(
                    liveRegion: true,
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: DsSpacing.sm),
                      child: Row(
                        children: [
                          Icon(Icons.keyboard_hide),
                          SizedBox(width: DsSpacing.sm),
                          Expanded(
                            child: Text(
                              HomeStrings.keyboardUnavailable,
                              key: Key('keyboard_unavailable_notice'),
                              style: TextStyle(fontSize: kMinFontSize),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
            controls: Card(
              margin: const EdgeInsets.only(bottom: DsSpacing.md),
              child: ValueListenableBuilder<bool>(
                valueListenable: contrast,
                builder: (context, enabled, _) => FocusRing(
                  borderRadius: DsRadius.lg,
                  child: Semantics(
                    hint: ThemeStrings.highContrastHint,
                    child: SwitchListTile(
                      key: const Key('high_contrast_switch'),
                      title: const Text(ThemeStrings.highContrastLabel),
                      value: enabled,
                      onChanged: (v) => contrast.setEnabled(v),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              DsActionButton(
                key: const Key('theory_button'),
                label: HomeStrings.theory,
                icon: Icons.menu_book,
                onPressed: onOpenTheory,
              ),
              DsActionButton(
                key: const Key('delete_data_button'),
                label: HomeStrings.deleteData,
                icon: Icons.shield_outlined,
                variant: DsButtonVariant.secondary,
                onPressed: onOpenPermissions,
              ),
              DsActionButton(
                key: const Key('refresh_hardware_button'),
                label: HomeStrings.refreshHardware,
                icon: Icons.refresh,
                variant: DsButtonVariant.secondary,
                onPressed: () =>
                    context.read<HomeBloc>().add(const HomeRefreshRequested()),
              ),
            ],
          ),
          itemCount: state.cards.length,
          itemBuilder: (context, index) {
            final card = state.cards[index];
            return HardwareCard(
              model: card,
              onTap: () => unawaited(_open(context, card)),
            );
          },
        );
      },
    );
  }
}
