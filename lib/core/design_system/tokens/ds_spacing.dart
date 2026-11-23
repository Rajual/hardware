import 'package:flutter/widgets.dart';

/// Escala espacial y radios estandarizados del sistema de diseño.
abstract final class DsSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Padding estándar del cuerpo de una pantalla.
  static const EdgeInsets pagePadding = EdgeInsets.all(lg);

  /// Padding interno estándar de una tarjeta.
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// Tamaño mínimo táctil accesible (WCAG / Material 3).
  static const double minTouchTarget = 48;
  static const Size minButtonSize = Size(minTouchTarget, minTouchTarget);
}

/// Radios de esquina estandarizados del sistema de diseño.
abstract final class DsRadius {
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 16;
  static const double pill = 9999;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get pillAll => BorderRadius.circular(pill);
}
