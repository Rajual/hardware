import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';

/// Dibuja un anillo visible alrededor de [child] mientras algún descendiente
/// tiene el foco del teclado (Req. 18.9). El color por defecto es `onSurface`,
/// con contraste ≥ 3:1 frente a las superficies del tema.
class FocusRing extends StatefulWidget {
  const FocusRing({
    required this.child,
    this.borderRadius = 12,
    this.color,
    super.key,
  });

  final Widget child;
  final double borderRadius;
  final Color? color;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.onSurface;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) {
        if (value != _focused) setState(() => _focused = value);
      },
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: _focused
              ? Border.all(color: color, width: kFocusRingWidth)
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}
