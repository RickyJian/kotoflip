class WidgetConstant {
  WidgetConstant._internal();

  static final WidgetConstant _instance = WidgetConstant._internal();

  factory WidgetConstant() => _instance;

  // toast
  static const int toastBorderRadius = 10;
  static const double toastMaxWidthFactor = 0.8;
  static const double toastBackgroundAlpha = 0.9;
  static const int toastBottomOffset = 20;
  static const int toastMarginHorizontal = 10;
  static const int toastMarginVertical = 10;
  static const int toastPaddingHorizontal = 2;
  static const int toastPaddingVertical = 10;
  static const int toastContentHorizontalSpace = 10;

  // card/dialog
  static const int horizontalPadding = 20;
  static const int verticalPadding = 5;
  static const double elevation = 4;
  static const int cardBorderRadius = 12;
}
