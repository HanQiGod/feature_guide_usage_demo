import 'package:flutter/material.dart';

/// 新功能锚点引导样式配置。
class HsNewFeatureGuideStyle {
  const HsNewFeatureGuideStyle({
    this.maskColor = const Color(0xB3000000),
    this.highlightPadding = 8,
    this.highlightRadius = 12,
    this.highlightBorderColor = const Color(0xFFFFFFFF),
    this.highlightBorderWidth = 2,
    this.cardBackgroundColor = Colors.white,
    this.cardPadding = const EdgeInsets.all(14),
    this.cardRadius = const BorderRadius.all(Radius.circular(12)),
    this.cardMaxWidth = 320,
    this.tooltipSpacing = 12,
    this.titleStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111827),
    ),
    this.descriptionStyle = const TextStyle(
      fontSize: 14,
      height: 1.4,
      color: Color(0xFF4B5563),
    ),
    this.primaryButtonStyle,
    this.secondaryButtonStyle,
  });

  /// 蒙层颜色。
  final Color maskColor;

  /// 高亮区域向外扩展的内边距。
  final double highlightPadding;

  /// 高亮区域圆角。
  final double highlightRadius;

  /// 高亮边框颜色。
  final Color highlightBorderColor;

  /// 高亮边框宽度。
  final double highlightBorderWidth;

  /// 提示卡片背景色。
  final Color cardBackgroundColor;

  /// 提示卡片内边距。
  final EdgeInsetsGeometry cardPadding;

  /// 提示卡片圆角。
  final BorderRadiusGeometry cardRadius;

  /// 提示卡片最大宽度。
  final double cardMaxWidth;

  /// 高亮区域和提示卡片间距。
  final double tooltipSpacing;

  /// 提示标题样式。
  final TextStyle titleStyle;

  /// 提示描述样式。
  final TextStyle descriptionStyle;

  /// 主按钮样式。
  final ButtonStyle? primaryButtonStyle;

  /// 次按钮样式。
  final ButtonStyle? secondaryButtonStyle;

  HsNewFeatureGuideStyle copyWith({
    Color? maskColor,
    double? highlightPadding,
    double? highlightRadius,
    Color? highlightBorderColor,
    double? highlightBorderWidth,
    Color? cardBackgroundColor,
    EdgeInsetsGeometry? cardPadding,
    BorderRadiusGeometry? cardRadius,
    double? cardMaxWidth,
    double? tooltipSpacing,
    TextStyle? titleStyle,
    TextStyle? descriptionStyle,
    ButtonStyle? primaryButtonStyle,
    ButtonStyle? secondaryButtonStyle,
  }) {
    return HsNewFeatureGuideStyle(
      maskColor: maskColor ?? this.maskColor,
      highlightPadding: highlightPadding ?? this.highlightPadding,
      highlightRadius: highlightRadius ?? this.highlightRadius,
      highlightBorderColor: highlightBorderColor ?? this.highlightBorderColor,
      highlightBorderWidth: highlightBorderWidth ?? this.highlightBorderWidth,
      cardBackgroundColor: cardBackgroundColor ?? this.cardBackgroundColor,
      cardPadding: cardPadding ?? this.cardPadding,
      cardRadius: cardRadius ?? this.cardRadius,
      cardMaxWidth: cardMaxWidth ?? this.cardMaxWidth,
      tooltipSpacing: tooltipSpacing ?? this.tooltipSpacing,
      titleStyle: titleStyle ?? this.titleStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      secondaryButtonStyle: secondaryButtonStyle ?? this.secondaryButtonStyle,
    );
  }
}
