import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:kotoflip/core/widgets/widget_constant.dart';

enum MsgToastType { info, success, error }

class MsgToast {
  static void show(BuildContext context, MsgToastType type, String msg) {
    final fToast = FToast()..init(context);
    fToast.removeQueuedCustomToasts();

    final prefix = switch (type) {
      MsgToastType.info => Icons.info_outline_rounded,
      MsgToastType.success => Icons.check_circle_outline_rounded,
      MsgToastType.error => Icons.cancel_outlined,
    };

    fToast.showToast(
      isDismissible: true,
      positionedToastBuilder: (toastContext, child, gravity) {
        final screenWidth = MediaQuery.sizeOf(toastContext).width;
        final keyboardHeight = MediaQuery.viewInsetsOf(toastContext).bottom;
        return Positioned(
          left: 0,
          right: 0,
          bottom: keyboardHeight + WidgetConstant.toastBottomOffset.h,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screenWidth * WidgetConstant.toastMaxWidthFactor,
              ),
              child: child,
            ),
          ),
        );
      },
      child: Builder(
        builder: (overlayContext) {
          final theme = Theme.of(overlayContext);
          final colorScheme = theme.colorScheme;
          final textTheme = theme.textTheme;
          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                WidgetConstant.toastBorderRadius.r,
              ),
              color: colorScheme.inverseSurface.withValues(
                alpha: WidgetConstant.toastBackgroundAlpha,
              ),
            ),
            margin: EdgeInsets.symmetric(
              horizontal: WidgetConstant.toastMarginHorizontal.w,
              vertical: WidgetConstant.toastMarginVertical.h,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: WidgetConstant.toastPaddingHorizontal.w,
              vertical: WidgetConstant.toastPaddingVertical.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: WidgetConstant.toastContentHorizontalSpace.w,
                  ),
                  child: Icon(prefix, color: colorScheme.onInverseSurface),
                ),
                Flexible(
                  child: Text(
                    msg,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onInverseSurface,
                    ),
                  ),
                ),
                SizedBox(width: WidgetConstant.toastContentHorizontalSpace.w),
              ],
            ),
          );
        },
      ),
    );
  }
}
