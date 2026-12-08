import 'package:flutter/material.dart';

final class LiveButtonStyle {
  final Widget? loadingWidget;

  final Color? backgroundColor;
  final Color? hoveredBackgroundColor;
  final Color? disabledBackgroundColor;

  final double? width;
  final double? height;

  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry borderRadius;

  final Duration animationDuration;
  final double pressedScale;
  final TextStyle? textStyle;
  const LiveButtonStyle({
    this.loadingWidget,
    this.backgroundColor,
    this.hoveredBackgroundColor,
    this.disabledBackgroundColor,
    this.width,
    this.height,
    this.textStyle,
    this.padding = EdgeInsets.zero,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.animationDuration = const Duration(milliseconds: 50),
    this.pressedScale = 0.9,
  });
}
