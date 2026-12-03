import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

Widget buildPlatformNativeView({
  required BuildContext context,
  required String viewType,
  required Map<String, Object> params,
  required void Function(int id) onCreated,
}) {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return UiKitView(
      viewType: viewType,
      creationParams: params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: onCreated,
    );
  }
  if (defaultTargetPlatform == TargetPlatform.macOS) {
    return AppKitView(
      viewType: viewType,
      creationParams: params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: onCreated,
    );
  }
  return PlatformViewLink(
    viewType: viewType,
    surfaceFactory: (context, controller) => AndroidViewSurface(
      controller: controller as AndroidViewController,
      gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
      hitTestBehavior: PlatformViewHitTestBehavior.opaque,
    ),
    onCreatePlatformView: (viewParams) {
      return PlatformViewsService.initExpensiveAndroidView(
          id: viewParams.id,
          viewType: viewType,
          layoutDirection: Directionality.of(context),
          creationParams: params,
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () => viewParams.onFocusChanged(true),
        )
        ..addOnPlatformViewCreatedListener(viewParams.onPlatformViewCreated)
        ..addOnPlatformViewCreatedListener(onCreated)
        ..create();
    },
  );
}
