import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/card_tag.dart';
import '../../../core/core.dart' as core;
import '../bloc/create_card_bloc.dart';

class CreateCardPage extends StatefulWidget {
  const CreateCardPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute(
      builder: (context) => const CreateCardPage(),
      fullscreenDialog: true,
    );
  }

  @override
  State<CreateCardPage> createState() => _CreateCardPageState();
}

class _CreateCardPageState extends State<CreateCardPage> {
  final _frontController = TextEditingController();
  final _backController = TextEditingController();

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  /// 新增與編輯標籤共用；[tag] 為 null 時是新增。
  /// [context] 必須位於 `BlocProvider<CreateCardBloc>` 之下。
  void _showTagDialog(BuildContext context, {CardTag? tag}) {
    final bloc = context.read<CreateCardBloc>();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: BlocListener<CreateCardBloc, CreateCardState>(
          listener: (context, state) {
            if (state is! CreateCardInitial) return;
            switch (state.cardTagState) {
              case CardTagState.none:
                break;
              case CardTagState.saved:
                Navigator.of(context).pop();
              case CardTagState.duplicated:
                core.MsgToast.show(
                  context,
                  core.MsgToastType.info,
                  '無法重複新增標籤。',
                );
              case CardTagState.limitReached:
                core.MsgToast.show(
                  context,
                  core.MsgToastType.info,
                  '每張卡片最多 ${CardTag.cardLimit} 個標籤。',
                );
            }
          },
          child: core.CardTagDialog(
            title: tag == null ? '新增標籤' : '編輯標籤',
            tag: tag,
            onSaved: (tag) => bloc.add(CardTagSaved(tag: tag)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(core.Constant().newCardPageAppName),
      ),
      body: BlocProvider<CreateCardBloc>(
        create: (context) => CreateCardBloc(),
        child: BlocListener<CreateCardBloc, CreateCardState>(
          listener: (context, state) {
            if (state is! CreateCardInitial) return;
            switch (state.cardState) {
              case CardState.none:
                break;
              case CardState.saved:
                _frontController.clear();
                _backController.clear();
              case CardState.frontIsEmpty:
                core.MsgToast.show(context, core.MsgToastType.info, '原文不可為空。');
              case CardState.backIsEmpty:
                core.MsgToast.show(context, core.MsgToastType.info, '譯文不可為空。');
              case CardState.duplicated:
                core.MsgToast.show(
                  context,
                  core.MsgToastType.info,
                  '原文、譯文不可重複。',
                );
            }
          },
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints.tight(
                Size(shortestSide * 0.85, shortestSide),
              ),
              child: BlocBuilder<CreateCardBloc, CreateCardState>(
                builder: (context, state) {
                  final (isFront, card) = switch (state) {
                    CreateCardInitial(:final isFront, :final card) => (
                      isFront,
                      card,
                    ),
                  };
                  return core.FlipCard(
                    frontLabel: '原文',
                    backLabel: '譯文',
                    tags: card.tags,
                    isFront: isFront,
                    frontController: _frontController,
                    backController: _backController,
                    editMode: true,
                    onFlipped: () =>
                        context.read<CreateCardBloc>().add(CardFlipped()),
                    onSaved: (front, back) => context
                        .read<CreateCardBloc>()
                        .add(CardSaved(front: front, back: back)),
                    onTagAddPressed: () => _showTagDialog(context),
                    onTagEditPressed: (tag) =>
                        _showTagDialog(context, tag: tag),
                    onTagDeletePressed: (id) => context
                        .read<CreateCardBloc>()
                        .add(CardTagDeleted(id: id)),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
