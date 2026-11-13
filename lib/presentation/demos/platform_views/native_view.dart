import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Identificador del tipo de vista registrado en Kotlin y Swift.
const String kNativeViewType = 'hardware/native_view';

/// Prefijo del canal por instancia (`hardware/native_view_<id>`).
const String kNativeViewChannelPrefix = 'hardware/native_view_';

/// Textos en español de la Vista_Nativa.
abstract final class NativeViewStrings {
  static const String semantics = 'Vista nativa';
}

/// Indica si la plataforma actual soporta Platform Views (Req. 11.11).
bool platformViewsSupported({bool? isWeb, TargetPlatform? target}) {
  if (isWeb ?? kIsWeb) return false;
  final platform = target ?? defaultTargetPlatform;
  return platform == TargetPlatform.android || platform == TargetPlatform.iOS;
}

/// Vista_Nativa (Req. 11.9, 11.10, 11.11).
///
/// - Android: `AndroidView` con Hybrid Composition.
/// - iOS: `UiKitView`.
///
/// Solo se usa cuando la plataforma admite Platform Views (`canOpenDemo`
/// ya exige disponibilidad real antes de abrir la demo); en cualquier otra
/// plataforma el componente es `unsupported` y la demo no se abre.
///
/// El [color] y el [text] viajan en `creationParams`; los cambios posteriores
/// se envían de inmediato por un `MethodChannel` propio de la instancia, por lo
/// que se reflejan muy por debajo de 500 ms.
class NativeView extends StatefulWidget {
  const NativeView({
    required this.color,
    required this.text,
    this.supportedOverride,
    super.key,
  });

  final Color color;
  final String text;

  /// Sustituye la detección de plataforma (pruebas).
  final bool? supportedOverride;

  @override
  State<NativeView> createState() => _NativeViewState();
}

class _NativeViewState extends State<NativeView> {
  MethodChannel? _channel;

  bool get _useNative => widget.supportedOverride ?? platformViewsSupported();

  Map<String, Object> get _params => <String, Object>{
    'color': widget.color.toARGB32(),
    'text': widget.text,
  };

  void _onCreated(int id) {
    _channel = MethodChannel('$kNativeViewChannelPrefix$id');
  }

  @override
  void didUpdateWidget(NativeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color || oldWidget.text != widget.text) {
      unawaited(_pushUpdate());
    }
  }

  Future<void> _pushUpdate() async {
    final channel = _channel;
    if (channel == null) return;
    try {
      await channel.invokeMethod<void>('update', _params);
    } on PlatformException {
      // La vista nativa ya no existe; se ignora.
    } on MissingPluginException {
      // Sin implementación nativa; el widget no cambia.
    }
  }

  @override
  void dispose() {
    _channel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (!_useNative) {
      // La demo solo se abre cuando el componente está disponible
      // (`canOpenDemo`); este widget vacío es una guarda defensiva, nunca
      // una implementación simulada visible para el usuario.
      child = const SizedBox.shrink();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      child = UiKitView(
        viewType: kNativeViewType,
        creationParams: _params,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,
      );
    } else {
      child = _hybridAndroidView();
    }
    return Semantics(
      label: '${NativeViewStrings.semantics}: ${widget.text}',
      container: true,
      child: child,
    );
  }

  /// Android con Hybrid Composition.
  Widget _hybridAndroidView() {
    return PlatformViewLink(
      viewType: kNativeViewType,
      surfaceFactory: (context, controller) => AndroidViewSurface(
        controller: controller as AndroidViewController,
        gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
        hitTestBehavior: PlatformViewHitTestBehavior.opaque,
      ),
      onCreatePlatformView: (params) {
        return PlatformViewsService.initExpensiveAndroidView(
            id: params.id,
            viewType: kNativeViewType,
            layoutDirection: Directionality.of(context),
            creationParams: _params,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..addOnPlatformViewCreatedListener(_onCreated)
          ..create();
      },
    );
  }
}
