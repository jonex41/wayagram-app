import 'dart:convert';

import 'package:flutter/material.dart';

class MomentHelper {
  static TextStyle textStyleFromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);

    return TextStyle(
      fontFamily: json['fontFamily'],
      fontSize: json['fontSize'].toDouble(),
      fontWeight: _parseFontWeight(json['fontWeight']),
      color: hexToColor(json['color']),
    );
  }

  static TextStyle textStyleFromJson2(Map<String, dynamic> json) {
    FontWeight? parseFontWeight(String? weight) {
      if (weight == null) return null;
      print("weight1 $weight");
      switch (weight) {
        case 'FontWeight.w100':
          return FontWeight.w100;
        case 'FontWeight.w200':
          return FontWeight.w200;
        case 'FontWeight.w300':
          return FontWeight.w300;
        case 'FontWeight.w400':
          return FontWeight.w400;
        case 'FontWeight.w500':
          return FontWeight.w500;
        case 'FontWeight.w600':
          return FontWeight.w600;
        case 'FontWeight.w700':
          return FontWeight.w700;
        case 'FontWeight.w800':
          return FontWeight.w800;
        case 'FontWeight.w900':
          return FontWeight.w900;
        default:
          return null;
      }
    }

    Color? parseColor(String? hex) {
      if (hex == null) return null;
      hex = hex.replaceFirst('#', '');
      return Color(int.parse(hex, radix: 16));
    }

    return TextStyle(
      fontFamily: json['fontFamily'],
      fontSize: 32.0,
      fontWeight: FontWeight.w500,
      color: parseColor(json["color"]),
    );
  }

  static FontWeight _parseFontWeight(String fontWeight) {
    switch (fontWeight) {
      case 'w100':
        return FontWeight.w100;
      case 'w200':
        return FontWeight.w200;
      case 'w300':
        return FontWeight.w300;
      case 'w400':
        return FontWeight.w400;
      case 'w500':
        return FontWeight.w500;
      case 'w600':
        return FontWeight.w600;
      case 'w700':
        return FontWeight.w700;
      case 'w800':
        return FontWeight.w800;
      case 'w900':
        return FontWeight.w900;
      default:
        return FontWeight.normal;
    }
  }

  static Color hexToColor(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    return Color(int.parse(hexColor, radix: 16));
  }

  static String colorToHex(Color color) {
    // Convert ARGB color to hex string (format: AARRGGBB)
    final argb =
        (color.a.round() << 24) |
        (color.r.round() << 16) |
        (color.g.round() << 8) |
        color.b.round();
    return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  static String rgbaToHex(double alpha, double red, double green, double blue) {
    int a = (alpha * 255).round();
    int r = (red * 255).round();
    int g = (green * 255).round();
    int b = (blue * 255).round();

    return '#${a.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${r.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${g.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${b.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }

  // String rgbaToHex(double alpha, double red, double green, double blue) {
  //   int a = (alpha * 255).round();
  //   int r = (red * 255).round();
  //   int g = (green * 255).round();
  //   int b = (blue * 255).round();

  //   return '#${a.toRadixString(16).padLeft(2, '0').toUpperCase()}'
  //          '${r.toRadixString(16).padLeft(2, '0').toUpperCase()}'
  //          '${g.toRadixString(16).padLeft(2, '0').toUpperCase()}'
  //          '${b.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  // }

  Color rgbaToColor(double alpha, double red, double green, double blue) {
    int a = (alpha * 255).round();
    int r = (red * 255).round();
    int g = (green * 255).round();
    int b = (blue * 255).round();

    return Color.fromARGB(a, r, g, b);
  }

  static String textStyleToJson(TextStyle textStyle) {
    return '''
    {
      "fontFamily": "${textStyle.fontFamily}",
      "fontSize": ${textStyle.fontSize},
      "fontWeight": "${textStyle.fontWeight}",
      "color": "${rgbaToHex(textStyle.color!.a, textStyle.color!.r, textStyle.color!.g, textStyle.color!.b)}"
    }
    ''';

    //  "fontFamily": style.fontFamily,
    // "fontSize": style.fontSize,
    // "fontWeight": style.fontWeight?.toString(), // e.g. "FontWeight.w500"
    // "color": style.color != null
    //     ? "#${style.color!.value.toRadixString(16).padLeft(8, '0')}"
    //     : null,
    // "fontStyle": style.fontStyle?.toString(),   // e.g. "FontStyle.italic"
    // "letterSpacing": style.letterSpacing,
    // "wordSpacing": style.wordSpacing,
    // "decoration": style.decoration?.toString(), // e.g. "TextDecoration.underline"
  }
}
