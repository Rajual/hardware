import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';
import 'package:hardware/features/home/domain/layout.dart';

import 'bloc/home_bloc.dart';
import 'home_strings.dart';
import 'widgets/catalog_layout.dart';
import 'widgets/device_summary_header.dart';
import 'widgets/hardware_card.dart';

/// Menú principal con las 21 tarjetas, Hero Panel diagnóstico, búsqueda
/// instantánea y filtros por categoría (Req. 1.1–1.9, 15.10, 17.10).
///
/// Requiere un [HomeBloc] provisto por un ancestro.
class HomePage extends StatefulWidget {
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

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  HomeCategory _selectedCategory = HomeCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    await widget.onOpenDemo(card.id);
    if (!bloc.isClosed) bloc.add(const HomeRefreshRequested());
  }

  bool _matchesFilter(HardwareCardModel card) {
    if (_selectedCategory != HomeCategory.all &&
        componentCategory(card.id) != _selectedCategory) {
      return false;
    }
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [
      card.name,
      card.id.name,
      componentCategoryEyebrow(card.id),
      componentSubtitle(card.id),
      card.hardwareInfo ?? '',
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = HomeCategory.all;
    });
  }

  int _countForCategory(List<HardwareCardModel> cards, HomeCategory cat) {
    if (cat == HomeCategory.all) return cards.length;
    return cards.where((c) => componentCategory(c.id) == cat).length;
  }

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final availableCount = state.cards
            .where((c) => canOpenDemo(c.availability))
            .length;
        final filteredCards = state.cards.where(_matchesFilter).toList();

        return DsCatalogTemplate(
          title: HomeStrings.title,
          loading: state.loading,
          loadingSemanticsLabel: HomeStrings.loading,
          wideBuilder: (w) => layoutFor(w) == LayoutKind.wide,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DsDeviceSummaryHeader(
                eyebrow: 'LABORATORIO DE SENSORES NATIVOS',
                subtitle:
                    'Instrumentación de hardware, telemetría y diagnósticos en tiempo real.',
                summaryText: HomeStrings.hardwareSummary(
                  availableCount,
                  state.cards.length,
                ),
                summaryKey: const Key('hardware_summary_label'),
                availableCount: availableCount,
                totalCount: state.cards.length,
                notice: !supportsKeyboardNavigation(
                  isWeb: kIsWeb,
                  platform: defaultTargetPlatform,
                )
                    ? Semantics(
                        liveRegion: true,
                        child: const Row(
                          children: [
                            Icon(Icons.keyboard_hide, size: 18),
                            SizedBox(width: DsSpacing.sm),
                            Expanded(
                              child: Text(
                                HomeStrings.keyboardUnavailable,
                                key: Key('keyboard_unavailable_notice'),
                                style: TextStyle(fontSize: kMinFontSize - 1),
                              ),
                            ),
                          ],
                        ),
                      )
                    : null,
                controls: Card(
                  margin: EdgeInsets.zero,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: widget.contrast,
                    builder: (context, enabled, _) => FocusRing(
                      borderRadius: DsRadius.lg,
                      child: Semantics(
                        hint: ThemeStrings.highContrastHint,
                        child: SwitchListTile(
                          key: const Key('high_contrast_switch'),
                          dense: true,
                          title: const Text(ThemeStrings.highContrastLabel),
                          value: enabled,
                          onChanged: (v) => widget.contrast.setEnabled(v),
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
                    onPressed: widget.onOpenTheory,
                  ),
                  DsActionButton(
                    key: const Key('delete_data_button'),
                    label: HomeStrings.deleteData,
                    icon: Icons.shield_outlined,
                    variant: DsButtonVariant.secondary,
                    onPressed: widget.onOpenPermissions,
                  ),
                  DsActionButton(
                    key: const Key('refresh_hardware_button'),
                    label: HomeStrings.refreshHardware,
                    icon: Icons.refresh,
                    variant: DsButtonVariant.secondary,
                    onPressed: () => context.read<HomeBloc>().add(
                      const HomeRefreshRequested(),
                    ),
                  ),
                ],
              ),
              TextField(
                key: const Key('home_search_field'),
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: kMinFontSize),
                decoration: InputDecoration(
                  hintText: HomeStrings.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          key: const Key('home_search_clear'),
                          tooltip: HomeStrings.clearFilters,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: ds.highContrast ? ds.neutralBg : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: DsSpacing.md,
                    vertical: DsSpacing.sm + 4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: DsRadius.mdAll,
                    borderSide: BorderSide(color: ds.subtleBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: DsRadius.mdAll,
                    borderSide: BorderSide(color: ds.subtleBorder),
                  ),
                ),
              ),
              const SizedBox(height: DsSpacing.sm + 2),
              Wrap(
                spacing: DsSpacing.sm,
                runSpacing: DsSpacing.xs,
                children: [
                  for (final cat in HomeCategory.values)
                    ChoiceChip(
                      key: ValueKey('home_category_${cat.name}'),
                      label: Text(
                        '${cat.label} (${_countForCategory(state.cards, cat)})',
                        style: TextStyle(
                          fontSize: kMinFontSize - 2,
                          fontWeight: _selectedCategory == cat
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedCategory == cat
                              ? scheme.onPrimary
                              : scheme.onSurface,
                        ),
                      ),
                      selected: _selectedCategory == cat,
                      selectedColor: scheme.primary,
                      backgroundColor: ds.highContrast
                          ? ds.neutralBg
                          : const Color(0xFFF1F5F9),
                      side: BorderSide(
                        color: _selectedCategory == cat
                            ? scheme.primary
                            : ds.subtleBorder,
                      ),
                      shape: const StadiumBorder(),
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                ],
              ),
              if (filteredCards.isEmpty) ...[
                const SizedBox(height: DsSpacing.md),
                DsSectionCard(
                  eyebrow: 'BÚSQUEDA SIN COINCIDENCIAS',
                  title: HomeStrings.emptySearchTitle,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DsActionButton(
                      key: const Key('home_clear_filters_button'),
                      label: HomeStrings.clearFilters,
                      icon: Icons.filter_alt_off_outlined,
                      variant: DsButtonVariant.secondary,
                      onPressed: _clearFilters,
                    ),
                  ),
                ),
              ],
            ],
          ),
          itemCount: filteredCards.length,
          itemBuilder: (context, index) {
            final card = filteredCards[index];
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
