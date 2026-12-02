import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';

class PlatformViewsState extends Equatable {
  const PlatformViewsState({required this.color, required this.text});

  final Color color;
  final String text;

  PlatformViewsState copyWith({Color? color, String? text}) =>
      PlatformViewsState(color: color ?? this.color, text: text ?? this.text);

  @override
  List<Object?> get props => [color.toARGB32(), text];
}
