import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/component_id.dart';
import '../../domain/entities/hardware_card_model.dart';
import '../../domain/rules/card_rules.dart';
import '../../domain/rules/layout.dart';
import '../widgets/focus_ring.dart';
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

  /// Control de alto contraste, conservado durante la sesión.
  final HighContrastController contrast;

  /// Abre la demo; la vista se refresca cuando el futuro se completa.
  final Future<void> Function(ComponentId id) onOpenDemo;
  final VoidCallback onOpenTheory;
  final VoidCallback onOpenPermissions;

  Future<void> _open(BuildContext context, HardwareCardModel card) async {
    final reason = demoBlockedReason(card.availability);
    if (reason != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${card.name}: $reason',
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
    return Scaffold(
      appBar: AppBar(title: const Text(HomeStrings.title)),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = layoutFor(constraints.maxWidth) == LayoutKind.wide;
              return FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Controls(
                        contrast: contrast,
                        onOpenTheory: onOpenTheory,
                        onOpenPermissions: onOpenPermissions,
                      ),
                      if (state.loading)
                        Semantics(
                          label: HomeStrings.loading,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: LinearProgressIndicator(),
                          ),
                        ),
                      const SizedBox(height: 8),
                      _Cards(
                        cards: state.cards,
                        wide: wide,
                        width: constraints.maxWidth - 32,
                        onTap: (card) => unawaited(_open(context, card)),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.contrast,
    required this.onOpenTheory,
    required this.onOpenPermissions,
  });

  final HighContrastController contrast;
  final VoidCallback onOpenTheory;
  final VoidCallback onOpenPermissions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!supportsKeyboardNavigation(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        ))
          Semantics(
            liveRegion: true,
            child: const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.keyboard_hide),
                  SizedBox(width: 8),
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
          ),
        ValueListenableBuilder<bool>(
          valueListenable: contrast,
          builder: (context, enabled, _) => FocusRing(
            borderRadius: 4,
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              key: const Key('theory_button'),
              onPressed: onOpenTheory,
              icon: const Icon(Icons.menu_book),
              label: const Text(HomeStrings.theory),
            ),
            OutlinedButton.icon(
              key: const Key('delete_data_button'),
              onPressed: onOpenPermissions,
              icon: const Icon(Icons.delete_outline),
              label: const Text(HomeStrings.deleteData),
            ),
          ],
        ),
      ],
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({
    required this.cards,
    required this.wide,
    required this.width,
    required this.onTap,
  });

  final List<HardwareCardModel> cards;
  final bool wide;
  final double width;
  final void Function(HardwareCardModel card) onTap;

  static const double _spacing = 12;
  static const double _minCardWidth = 300;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(
        children: [
          for (final card in cards)
            Padding(
              padding: const EdgeInsets.only(bottom: _spacing),
              child: HardwareCard(model: card, onTap: () => onTap(card)),
            ),
        ],
      );
    }
    final columns = ((width + _spacing) / (_minCardWidth + _spacing))
        .floor()
        .clamp(2, 6);
    final cardWidth = (width - _spacing * (columns - 1)) / columns;
    return Wrap(
      spacing: _spacing,
      runSpacing: _spacing,
      children: [
        for (final card in cards)
          SizedBox(
            width: cardWidth,
            child: HardwareCard(model: card, onTap: () => onTap(card)),
          ),
      ],
    );
  }
}
