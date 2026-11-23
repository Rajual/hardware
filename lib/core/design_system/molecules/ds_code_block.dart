import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M6: Contenedor terminal oscuro `#0F172A` (Stitch MOL·06)
/// con barra superior de consola, ruta de archivo y código monoespaciado.
class DsCodeBlock extends StatelessWidget {
  const DsCodeBlock({
    required this.code,
    this.sourcePath,
    this.semanticsLabel,
    this.scrollKey,
    this.codeKey,
    this.sourceKey,
    super.key,
  });

  final String code;
  final String? sourcePath;
  final String? semanticsLabel;
  final Key? scrollKey;
  final Key? codeKey;
  final Key? sourceKey;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sourcePath != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpacing.sm + 2,
              vertical: DsSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: ds.neutralBg,
              borderRadius: DsRadius.smAll,
              border: Border.all(color: ds.subtleBorder),
            ),
            child: Text(
              sourcePath!,
              key: sourceKey,
              style: DsTypography.monoCode(color: ds.neutralFg),
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
        ],
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: ds.codeSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ds.codeBorder,
              width: ds.highContrast ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DsSpacing.md,
                  vertical: DsSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: ds.codeBorder.withValues(alpha: 0.55),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(11),
                  ),
                ),
                child: Row(
                  children: [
                    _dot(const Color(0xFFF43F5E)),
                    const SizedBox(width: 6),
                    _dot(const Color(0xFFF59E0B)),
                    const SizedBox(width: 6),
                    _dot(const Color(0xFF10B981)),
                  ],
                ),
              ),
              Semantics(
                container: true,
                label: semanticsLabel ?? 'Fragmento de código',
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SingleChildScrollView(
                    key: scrollKey,
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      code.trim(),
                      key: codeKey,
                      style: DsTypography.monoCode(color: ds.onCodeSurface),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _dot(Color color) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
