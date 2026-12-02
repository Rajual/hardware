import 'package:equatable/equatable.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';

class HomeState extends Equatable {
  const HomeState({required this.cards, this.loading = false});

  final List<HardwareCardModel> cards;
  final bool loading;

  HomeState copyWith({List<HardwareCardModel>? cards, bool? loading}) =>
      HomeState(cards: cards ?? this.cards, loading: loading ?? this.loading);

  @override
  List<Object?> get props => [cards, loading];
}
