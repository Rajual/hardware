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
import 'widgets/device_summary_header.dart';
import 'widgets/hardware_card.dart';

/// Menú principal adaptativo: móvil (`compact`), tablet (`medium`) y
/// escritorio/web (`expanded` con barra lateral).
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
      _selectedCategory = HomeCategory.all;
      _query = '';
    });
  }

  IconData _categoryIcon(HomeCategory cat) => switch (cat) {
    HomeCategory.all => Icons.apps_rounded,
    HomeCategory.sensors => Icons.sensors_rounded,
    HomeCategory.connectivity => Icons.wifi_tethering_rounded,
    HomeCategory.media => Icons.perm_media_outlined,
    HomeCategory.input => Icons.touch_app_outlined,
    HomeCategory.native => Icons.memory_rounded,
  };

  List<Widget> _buildTopActions(BuildContext context) => [
    IconButton(
      key: const Key('theory_button'),
      tooltip: HomeStrings.theory,
      icon: const Icon(Icons.menu_book_outlined),
      onPressed: widget.onOpenTheory,
    ),
    IconButton(
      key: const Key('delete_data_button'),
      tooltip: HomeStrings.deleteData,
      icon: const Icon(Icons.shield_outlined),
      onPressed: widget.onOpenPermissions,
    ),
    ValueListenableBuilder<bool>(
      valueListenable: widget.contrast,
      builder: (context, enabled, _) => IconButton(
        key: const Key('high_contrast_switch'),
        tooltip: ThemeStrings.highContrastLabel,
        icon: Icon(enabled ? Icons.contrast : Icons.contrast_outlined),
        onPressed: () => widget.contrast.setEnabled(!enabled),
      ),
    ),
    IconButton(
      key: const Key('refresh_hardware_button'),
      tooltip: HomeStrings.refreshHardware,
      icon: const Icon(Icons.refresh),
      onPressed: () =>
          context.read<HomeBloc>().add(const HomeRefreshRequested()),
    ),
    const SizedBox(width: 4),
  ];

  Widget _buildCatalogGrid(
    BuildContext context,
    List<HardwareCardModel> filtered,
    double availableWidth,
  ) {
    final cols = catalogColumnsFor(availableWidth);
    if (cols <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < filtered.length; i++) ...[
            HardwareCard(
              model: filtered[i],
              onTap: () => _open(context, filtered[i]),
            ),
            if (i < filtered.length - 1)
              const SizedBox(height: DsSpacing.sm + 2),
          ],
        ],
      );
    }

    const gap = DsSpacing.md;
    const horizontalPad = 32.0;
    final cardWidth =
        ((availableWidth - horizontalPad - gap * (cols - 1)) / cols).clamp(
          260.0,
          440.0,
        );

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final card in filtered)
          SizedBox(
            width: cardWidth,
            child: HardwareCard(
              model: card,
              onTap: () => _open(context, card),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    final hc = ds.highContrast;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = screenSizeClassFor(constraints.maxWidth);
        final isExpanded = sizeClass == ScreenSizeClass.expanded;

        return Scaffold(
          appBar: AppBar(
            title: const Text(HomeStrings.title),
            actions: _buildTopActions(context),
          ),
          body: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              final availableCount = state.cards
                  .where((c) => c.availability == Availability.available)
                  .length;
              final filtered = state.cards.where(_matchesFilter).toList();
              final hasActiveFilter =
                  _selectedCategory != HomeCategory.all ||
                  _query.trim().isNotEmpty;

              final contentWidth = isExpanded
                  ? constraints.maxWidth - 200
                  : constraints.maxWidth;

              final mainList = ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (state.loading) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: DsSpacing.sm),
                  ],
                  DsDeviceSummaryHeader(
                    eyebrow: '',
                    subtitle: '',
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
                                Icon(Icons.keyboard_hide, size: 16),
                                SizedBox(width: DsSpacing.xs),
                                Expanded(
                                  child: Text(
                                    HomeStrings.keyboardUnavailable,
                                    key: Key('keyboard_unavailable_notice'),
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                    actions: const [],
                  ),
                  TextField(
                    key: const Key('home_search_field'),
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: HomeStrings.searchHint,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              key: const Key('home_search_clear'),
                              tooltip: HomeStrings.clearFilters,
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close, size: 18),
                            )
                          : null,
                      filled: true,
                      fillColor: hc
                          ? scheme.surfaceContainerHighest
                          : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(
                          color: hc
                              ? ds.subtleBorder
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(
                          color: hc
                              ? ds.subtleBorder
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                    ),
                  ),
                  if (!isExpanded) ...[
                    const SizedBox(height: DsSpacing.sm + 2),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final cat in HomeCategory.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: Key('home_category_${cat.name}'),
                                label: Text(cat.label),
                                selected: _selectedCategory == cat,
                                showCheckmark: false,
                                shape: const StadiumBorder(),
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = cat),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: DsSpacing.md),
                  if (filtered.isEmpty)
                    DsEmptyState(
                      icon: Icons.search_off,
                      message: HomeStrings.emptySearchTitle,
                      action: hasActiveFilter
                          ? DsActionButton(
                              key: const Key('home_clear_filters_button'),
                              label: HomeStrings.clearFilters,
                              icon: Icons.filter_alt_off,
                              variant: DsButtonVariant.secondary,
                              onPressed: _clearFilters,
                            )
                          : null,
                    )
                  else
                    _buildCatalogGrid(context, filtered, contentWidth),
                ],
              );

              if (!isExpanded) return mainList;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NavigationRail(
                    extended: constraints.maxWidth >= 1180,
                    selectedIndex: HomeCategory.values.indexOf(
                      _selectedCategory,
                    ),
                    onDestinationSelected: (idx) => setState(
                      () => _selectedCategory = HomeCategory.values[idx],
                    ),
                    backgroundColor: hc
                        ? scheme.surfaceContainerLowest
                        : Colors.white,
                    destinations: [
                      for (final cat in HomeCategory.values)
                        NavigationRailDestination(
                          icon: Icon(
                            _categoryIcon(cat),
                            key: Key('home_category_${cat.name}'),
                          ),
                          label: Text(cat.label),
                        ),
                    ],
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: hc ? ds.subtleBorder : const Color(0xFFE5E7EB),
                  ),
                  Expanded(child: mainList),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
