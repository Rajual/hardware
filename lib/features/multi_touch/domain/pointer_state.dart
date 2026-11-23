import 'package:equatable/equatable.dart';

enum GestureKind { tap, doubleTap, pinch, rotate, drag }

class PointerState extends Equatable {
  const PointerState({this.active = 0, this.lastGesture});

  final int active;
  final GestureKind? lastGesture;

  @override
  List<Object?> get props => [active, lastGesture];
}
