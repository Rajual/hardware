import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'native_view_platform.dart';

/// Identificador del tipo de vista nativa.
const String kNativeViewType = 'hardware/native_view';

/// Prefijo del canal por instancia (`hardware/native_view_<id>`).
const String kNativeViewChannelPrefix = 'hardware/native_view_';

/// Textos en español de la vista nativa.
abstract final class NativeViewStrings {
  static const String semantics = 'Vista nativa';
}

/// Indica si la plataforma actual soporta Platform Views.
bool platformViewsSupported({bool? isWeb, TargetPlatform? target}) {
  if (isWeb ?? kIsWeb) return true;
  final platform = target ?? defaultTargetPlatform;
  return platform == TargetPlatform.android ||
      platform == TargetPlatform.iOS ||
      platform == TargetPlatform.macOS;
}

/// Vista nativa embebida mediante Platform Views.
class NativeView extends StatefulWidget {
  const NativeView({
    required this.color,
    required this.text,
    this.supportedOverride,
    super.key,
  });

  final Color color;
  final String text;

  /// Sustituye la detección de plataforma en pruebas.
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
    final Widget child = _useNative
        ? buildPlatformNativeView(
            context: context,
            viewType: kNativeViewType,
            params: _params,
            onCreated: _onCreated,
          )
        : const SizedBox.shrink();

    return Semantics(
      label: '${NativeViewStrings.semantics}: ${widget.text}',
      container: true,
      child: child,
    );
  }
}
