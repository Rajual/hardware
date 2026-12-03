import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

@JS('document.createElement')
external JSObject _createElement(String tag);

final Map<int, JSObject> _elements = {};
bool _registered = false;

Widget buildPlatformNativeView({
  required BuildContext context,
  required String viewType,
  required Map<String, Object> params,
  required void Function(int id) onCreated,
}) {
  if (!_registered) {
    _registered = true;
    ui_web.platformViewRegistry.registerViewFactory(viewType, (
      int viewId, {
      Object? params,
    }) {
      final div = _createElement('div');
      final style = div.getProperty<JSObject>('style'.toJS);
      style.setProperty('width'.toJS, '100%'.toJS);
      style.setProperty('height'.toJS, '100%'.toJS);
      style.setProperty('display'.toJS, 'flex'.toJS);
      style.setProperty('alignItems'.toJS, 'center'.toJS);
      style.setProperty('justifyContent'.toJS, 'center'.toJS);
      style.setProperty('color'.toJS, '#FFFFFF'.toJS);
      style.setProperty('fontWeight'.toJS, '600'.toJS);
      style.setProperty('borderRadius'.toJS, '12px'.toJS);
      _elements[viewId] = div;
      return div;
    });
  }

  return HtmlElementView(
    viewType: viewType,
    creationParams: params,
    onPlatformViewCreated: (id) {
      final div = _elements[id];
      if (div != null) {
        final color = params['color'] as int? ?? 0xFF1565C0;
        final hex = '#${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
        final style = div.getProperty<JSObject>('style'.toJS);
        style.setProperty('backgroundColor'.toJS, hex.toJS);
        div.setProperty('textContent'.toJS, (params['text'] as String? ?? '').toJS);
      }
      onCreated(id);
    },
  );
}
