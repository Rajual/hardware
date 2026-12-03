import 'package:flutter/widgets.dart';

Widget buildPlatformNativeView({
  required BuildContext context,
  required String viewType,
  required Map<String, Object> params,
  required void Function(int id) onCreated,
}) => const SizedBox.shrink();
