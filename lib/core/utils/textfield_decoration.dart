import 'package:flutter/material.dart';
import 'package:taskmanager/core/global/global.dart';

class TextFieldDecoration {
  static InputDecoration commonTextfield({
    String hintText = "",
    Widget? prefixIcon,
    Widget? prefix,
    Widget? suffixIcon,
    TextStyle? hintStyle,
    bool? isDense,
    EdgeInsetsGeometry? contentPadding,
    Color borderColor = const Color(0xFFD9D9D9),
    double borderRadius = 5.0,
  }) {
    return InputDecoration(
      prefix: prefix,
      isDense: isDense,
      contentPadding: contentPadding,
      hintText: hintText,
      hintStyle:
          hintStyle ??
          customisedStyle(const Color(0xFF5B5B5B), FontWeight.w500, 12.0),

      border: InputBorder.none,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }
}
