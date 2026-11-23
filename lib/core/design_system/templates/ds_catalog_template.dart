import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Template T1: Pantalla de catálogo con encabezado superior, indicador de
/// carga opcional y grilla responsiva (1 columna en compacto, 2..6 en amplio).
class DsCatalogTemplate extends StatelessWidget {
  const DsCatalogTemplate({
    required this.title,
    required this.header,
    required this.itemCount,
    required this.itemBuilder,
    required this.wideBuilder,
    this.loading = false,
    this.loadingSemanticsLabel,
    this.minCardWidth = 300,
    super.key,
  });

  final String title;
  final Widget header;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool Function(double maxWidth) wideBuilder;
  final bool loading;
  final String? loadingSemanticsLabel;
  final double minCardWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = wideBuilder(constraints.maxWidth);
          final innerWidth = constraints.maxWidth - (DsSpacing.lg * 2);
          return FocusTraversalGroup(
            policy: ReadingOrderTraversalPolicy(),
            child: SingleChildScrollView(
              padding: DsSpacing.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  if (loading)
                    Semantics(
                      label: loadingSemanticsLabel,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: DsSpacing.sm),
                        child: LinearProgressIndicator(),
                      ),
                    ),
                  const SizedBox(height: DsSpacing.sm),
                  if (!wide)
                    Column(
                      children: [
                        for (var i = 0; i < itemCount; i++)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: DsSpacing.md,
                            ),
                            child: itemBuilder(context, i),
                          ),
                      ],
                    )
                  else
                    _buildWideGrid(context, innerWidth),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWideGrid(BuildContext context, double width) {
    final columns = ((width + DsSpacing.md) / (minCardWidth + DsSpacing.md))
        .floor()
        .clamp(2, 6);
    final cardWidth = (width - DsSpacing.md * (columns - 1)) / columns;
    return Wrap(
      spacing: DsSpacing.md,
      runSpacing: DsSpacing.md,
      children: [
        for (var i = 0; i < itemCount; i++)
          SizedBox(width: cardWidth, child: itemBuilder(context, i)),
      ],
    );
  }
}
