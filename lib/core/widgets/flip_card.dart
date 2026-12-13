import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/card_tag.dart';
import '../../models/models.dart';
import 'rounded_label.dart';
import 'dashed_rrect_chip.dart';
import 'card_tag_chip.dart';
import 'widget_constant.dart';

class FlipCard extends StatelessWidget {
  const FlipCard({
    super.key,
    required this.frontLabel,
    required this.backLabel,
    this.tags = const [],
    this.isFront = true,
    this.frontController,
    this.backController,
    this.editMode = false,
    this.onFlipped,
    this.onSaved,
    this.onTagAddPressed,
    this.onTagEditPressed,
    this.onTagDeletePressed,
  });

  final String frontLabel;
  final String backLabel;
  final bool isFront;
  final bool editMode;
  final VoidCallback? onFlipped;
  final void Function(String front, String back)? onSaved;
  final TextEditingController? frontController;
  final TextEditingController? backController;

  // card tag chip
  final List<CardTag> tags;
  final void Function(CardTag tag)? onTagEditPressed;
  final VoidCallback? onTagAddPressed;
  final void Function(String id)? onTagDeletePressed;

  // private constant
  static const int _maxTextLength = 50;
  static const int _labelSpacing = 8;
  static const int _tagBorderRadius = 8;
  static const int _tagHorizontalPadding = 8;
  static const int _tagVerticalPadding = 4;
  static const double _tagFontSize = 14;
  static const double _tagContentHeight = 20;
  static const double _tagBorderWidth = 1;
  static const int _chipDash = 6;
  static const int _chipGap = 4;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: WidgetConstant.elevation,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WidgetConstant.cardBorderRadius.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // header
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: WidgetConstant.horizontalPadding.w,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RoundedLabel(
                    text: isFront ? frontLabel : backLabel,
                    horizontalPadding: 12.w,
                    verticalPadding: 4.h,
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.flip),
                    onPressed: onFlipped,
                  ),
                ],
              ),
            ),
          ),
          // content
          Expanded(
            flex: 4,
            child: Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: WidgetConstant.horizontalPadding.w,
              ),
              child: TextField(
                controller: isFront ? frontController : backController,
                style: TextStyle(fontSize: 40.sp),
                expands: true,
                maxLines: null,
                maxLength: FlipCard._maxTextLength,
                textAlign: TextAlign.center,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: isFront ? frontLabel : backLabel,
                  hintStyle: TextStyle(color: Colors.black26, fontSize: 40.sp),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          // label
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsetsGeometry.symmetric(
                vertical: WidgetConstant.verticalPadding.h,
                horizontal: WidgetConstant.horizontalPadding.w,
              ),
              child: SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: FlipCard._labelSpacing.w,
                  runSpacing: FlipCard._labelSpacing.h,
                  children: [
                    ...tags.map(
                      (tag) => CardTagChip(
                        key: ValueKey(tag.id),
                        tag: tag,
                        editMode: editMode,
                        borderRadius: FlipCard._tagBorderRadius.r,
                        borderWidth: FlipCard._tagBorderWidth,
                        horizontalPadding: FlipCard._tagHorizontalPadding.w,
                        verticalPadding: FlipCard._tagVerticalPadding.h,
                        fontSize: FlipCard._tagFontSize.sp,
                        contentHeight: FlipCard._tagContentHeight.r,
                        onEdited: onTagEditPressed,
                        onDeleted: onTagDeletePressed,
                      ),
                    ),
                    if (editMode && tags.length < CardTag.cardLimit)
                      DashedRRectChip(
                        height:
                            FlipCard._tagContentHeight.r +
                            2 * FlipCard._tagVerticalPadding.h +
                            2 * FlipCard._tagBorderWidth,
                        text: '#新增標籤',
                        fontSize: FlipCard._tagFontSize.sp,
                        color: Colors.green,
                        dash: FlipCard._chipDash.w,
                        gap: FlipCard._chipGap.w,
                        radius: FlipCard._tagBorderRadius.r,
                        strokeWidth: FlipCard._tagBorderWidth,
                        horizontalPadding:
                            FlipCard._tagHorizontalPadding.w +
                            FlipCard._tagBorderWidth,
                        onTap: onTagAddPressed,
                      ),
                  ],
                ),
              ),
            ),
          ),
          // footer
          if (editMode)
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: WidgetConstant.horizontalPadding.w,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      child: const Text('清除'),
                      onPressed: () => isFront
                          ? frontController?.clear()
                          : backController?.clear(),
                    ),
                    TextButton(
                      child: const Text('存檔'),
                      onPressed: () => onSaved?.call(
                        frontController!.text,
                        backController!.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
