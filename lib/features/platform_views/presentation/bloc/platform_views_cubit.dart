import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Colores seleccionables para la Vista_Nativa.
const List<Color> kNativeViewColors = [
  Color(0xFF1565C0),
  Color(0xFF2E7D32),
  Color(0xFFC62828),
  Color(0xFF6A1B9A),
];

const int kNativeViewTextMax = 100;

class PlatformViewsState extends Equatable {
  const PlatformViewsState({required this.color, required this.text});

  final Color color;
  final String text;

  PlatformViewsState copyWith({Color? color, String? text}) =>
      PlatformViewsState(color: color ?? this.color, text: text ?? this.text);

  @override
  List<Object?> get props => [color.toARGB32(), text];
}

/// Cubit de la demo de Platform Views (Req. 11.9-11.11).
class PlatformViewsCubit extends Cubit<PlatformViewsState> {
  PlatformViewsCubit()
    : super(
        PlatformViewsState(
          color: kNativeViewColors.first,
          text: 'Hola desde Flutter',
        ),
      );

  void setColor(Color color) => emit(state.copyWith(color: color));

  void setText(String text) => emit(
    state.copyWith(
      text: text.length > kNativeViewTextMax
          ? text.substring(0, kNativeViewTextMax)
          : text,
    ),
  );
}
