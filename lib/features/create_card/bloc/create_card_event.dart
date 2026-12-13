part of 'create_card_bloc.dart';

@immutable
sealed class CreateCardEvent extends Equatable {
  const CreateCardEvent();

  @override
  List<Object?> get props => [];
}

final class CardFlipped extends CreateCardEvent {
  @override
  List<Object?> get props => [];
}

final class CardTagSaved extends CreateCardEvent {
  const CardTagSaved({required this.tag});

  final model.CardTag tag;

  @override
  List<Object?> get props => [tag];
}

final class CardTagDeleted extends CreateCardEvent {
  const CardTagDeleted({required this.id});

  final String id;

  @override
  List<Object?> get props => [id];
}

final class CardSaved extends CreateCardEvent {
  const CardSaved({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
