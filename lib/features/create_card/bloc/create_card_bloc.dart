import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:ulid/ulid.dart';

import '../../../models/models.dart' as model;

part 'create_card_event.dart';

part 'create_card_state.dart';

class CreateCardBloc extends Bloc<CreateCardEvent, CreateCardState> {
  CreateCardBloc() : super(const CreateCardInitial()) {
    on<CardFlipped>(_cardFlipped);
    on<CardSaved>(_cardSaved);
    on<CardTagSaved>(_cardTagSaved);
    on<CardTagDeleted>(_cardTagDeleted);
  }

  void _cardFlipped(CardFlipped event, Emitter<CreateCardState> emit) {
    if (state case CreateCardInitial(:final isFront, :final card)) {
      emit(CreateCardInitial(isFront: !isFront, card: card));
    }
  }

  void _cardSaved(CardSaved event, Emitter<CreateCardState> emit) {
    if (state case CreateCardInitial(:final card)) {
      final front = event.front.trim();
      final back = event.back.trim();
      var state = CardState.none;
      if (front.isEmpty) {
        state = CardState.frontIsEmpty;
      } else if (back.isEmpty) {
        state = CardState.backIsEmpty;
      } else if (front == back) {
        state = CardState.duplicated;
      }
      if (state != CardState.none) {
        final isFront = state == CardState.frontIsEmpty;
        emit(CreateCardInitial(isFront: isFront, card: card, cardState: state));
        emit(CreateCardInitial(isFront: isFront, card: card));
        return;
      }

      final updated = card.copyWith(front: front, back: back);
      // TODO: save in sqlite

      emit(CreateCardInitial(card: updated, cardState: CardState.saved));
      emit(const CreateCardInitial());
    }
  }

  void _cardTagSaved(CardTagSaved event, Emitter<CreateCardState> emit) {
    if (state case CreateCardInitial(:final isFront, :final card)) {
      // 檢查上線
      if (event.tag.id.isEmpty && card.tags.length >= model.CardTag.cardLimit) {
        emit(
          CreateCardInitial(
            isFront: isFront,
            card: card,
            cardTagState: CardTagState.limitReached,
          ),
        );
        emit(CreateCardInitial(isFront: isFront, card: card));
        return;
      }
      // 檢查是否重複
      if (card.tags.any(
        (t) => t.id != event.tag.id && t.text == event.tag.text,
      )) {
        emit(
          CreateCardInitial(
            isFront: isFront,
            card: card,
            cardTagState: CardTagState.duplicated,
          ),
        );
        emit(CreateCardInitial(isFront: isFront, card: card));
        return;
      }

      final tags = event.tag.id.isEmpty
          ? [...card.tags, event.tag.copyWith(id: Ulid().toBase32())]
          : card.tags
                .map(
                  (t) => t.id == event.tag.id
                      ? t.copyWith(text: event.tag.text)
                      : t,
                )
                .toList();
      final c = card.copyWith(tags: tags);
      emit(
        CreateCardInitial(
          isFront: isFront,
          card: c,
          cardTagState: CardTagState.saved,
        ),
      );
      // reset state
      emit(CreateCardInitial(isFront: isFront, card: c));
    }
  }

  void _cardTagDeleted(CardTagDeleted event, Emitter<CreateCardState> emit) {
    if (state case CreateCardInitial(:final isFront, :final card)) {
      emit(
        CreateCardInitial(
          isFront: isFront,
          card: card.copyWith(
            tags: card.tags.where((t) => t.id != event.id).toList(),
          ),
        ),
      );
    }
  }
}
