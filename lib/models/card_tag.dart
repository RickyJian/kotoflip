import 'package:equatable/equatable.dart';

class CardTag extends Equatable {
  const CardTag({required this.id, required this.text});

  final String id;
  final String text;

  static const cardLimit = 5;

  CardTag copyWith({String? id, String? text}) {
    return CardTag(id: id ?? this.id, text: text ?? this.text);
  }

  @override
  List<Object?> get props => [id, text];
}
