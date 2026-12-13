part of 'create_card_bloc.dart';

enum CardState { none, saved, frontIsEmpty, backIsEmpty, duplicated }

enum CardTagState { none, saved, duplicated, limitReached }

@immutable
sealed class CreateCardState extends Equatable {
  const CreateCardState();

  @override
  List<Object?> get props => [];
}

final class CreateCardInitial extends CreateCardState {
  const CreateCardInitial({
    this.isFront = true,
    this.card = const model.FlipCard.init(),
    this.cardState = CardState.none,
    this.cardTagState = CardTagState.none,
  });

  final bool isFront;
  final model.FlipCard card;
  final CardState cardState;
  final CardTagState cardTagState;

  @override
  List<Object?> get props => [isFront, card, cardState, cardTagState];
}
