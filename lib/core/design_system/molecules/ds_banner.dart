import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Molécula M1: Banner semántico "Instrumental Nativo" (Stitch MOL·01)
/// con radio 14px, borde hairline 1px, barra lateral de acento de 4px e ícono mecanizado.
class DsBanner extends StatelessWidget {
  const DsBanner({
    required this.message,
    this.tone = DsTone.info,
    this.title,
    this.icon,
    this.actions = const [],
    this.messageKey,
    super.key,
  });

  final String message;
  final DsTone tone;
  final String? title;
  final IconData? icon;
  final List<Widget> actions;
  final Key? messageKey;

  IconData _defaultIcon() => switch (tone) {
    DsTone.danger => Icons.error_outline,
    DsTone.warning => Icons.warning_amber_rounded,
    DsTone.success => Icons.check_circle_outline,
    DsTone.info || DsTone.neutral => Icons.info_outline,
  };

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final colors = ds.forTone(tone);
    final borderColor = colors.border ?? colors.foreground;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: DsRadius.lgAll,
          border: Border.all(
            color: borderColor,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        child: ClipRRect(
          borderRadius: DsRadius.lgAll,
          child: Container(
            padding: const EdgeInsets.all(DsSpacing.md),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: colors.foreground, width: 4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.foreground.withValues(alpha: 0.10),
                        borderRadius: DsRadius.smAll,
                        border: Border.all(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        icon ?? _defaultIcon(),
                        color: colors.foreground,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: DsSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (title != null) ...[
                            Text(
                              title!,
                              style: TextStyle(
                                fontSize: kMinFontSize,
                                fontWeight: FontWeight.w700,
                                color: colors.foreground,
                              ),
                            ),
                            const SizedBox(height: DsSpacing.xs),
                          ],
                          Text(
                            message,
                            key: messageKey,
                            style: TextStyle(
                              fontSize: kMinFontSize,
                              color: colors.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: DsSpacing.sm),
                  Wrap(
                    spacing: DsSpacing.sm,
                    runSpacing: DsSpacing.sm,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
