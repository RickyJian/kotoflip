import 'package:equatable/equatable.dart';
import 'package:kotoflip/models/card_tag.dart';

class FlipCard extends Equatable {
  FlipCard({
    required this.front,
    required this.back,
    List<CardTag> tags = const [],
    this.createTime,
  }) : tags = List.unmodifiable(tags);

  const FlipCard.init()
    : front = '',
      back = '',
      tags = const [],
      createTime = null;

  final String front;
  final String back;

  final List<CardTag> tags;
  final DateTime? createTime;

  FlipCard copyWith({
    String? front,
    String? back,
    List<CardTag>? tags,
    DateTime? createTime,
  }) {
    return FlipCard(
      front: front ?? this.front,
      back: back ?? this.back,
      tags: tags ?? this.tags,
      createTime: createTime ?? this.createTime,
    );
  }

  @override
  List<Object?> get props => [front, back, tags, createTime];
}
