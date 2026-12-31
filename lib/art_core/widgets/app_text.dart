import 'package:flutter/material.dart';
import 'dart:math' as math;

class AppText extends StatelessWidget {
  final TextStyle? style;
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? fontFamily;

  const AppText(
    this.text, {
    this.style,
    super.key,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.fontFamily,
  });

  const AppText.heading(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight = FontWeight.bold,
    this.color,
    this.textAlign,
    this.overflow,
    this.maxLines,
  }) : style = null,
       fontFamily = null;

  const AppText.subHeading(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight = FontWeight.w600,
    this.color,
    this.textAlign,
    this.overflow,
    this.maxLines,
  }) : style = null,
       fontFamily = null;

  const AppText.body(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight = FontWeight.normal,
    this.color,
    this.textAlign,
    this.overflow,
    this.maxLines,
  }) : style = null,
       fontFamily = null;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
      style:
          style ??
          TextStyle(
            fontSize: math.max(fontSize ?? 15, 14),
            height: 1.4,
            fontWeight: fontWeight,
            color:
                color ??
                (fontWeight == FontWeight.bold
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurfaceVariant),
            fontFamily: fontFamily,
          ),
    );
  }
}
