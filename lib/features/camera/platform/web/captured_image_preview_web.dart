import 'package:flutter/widgets.dart';

Widget buildCapturedImage({
  required String path,
  required double size,
  required Widget fallback,
}) => Image.network(
  path,
  width: size,
  height: size,
  fit: BoxFit.cover,
  errorBuilder: (_, _, _) => fallback,
);
