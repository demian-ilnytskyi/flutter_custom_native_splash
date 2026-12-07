import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

class ColorNullableConverter implements JsonConverter<Color?, dynamic> {
  const ColorNullableConverter();

  @override
  Color? fromJson(dynamic json) {
    if (json == null) return null;

    final value = json.toString().trim();
    if (value.isEmpty) return null;

    // If already numeric (e.g. 4294198070)
    final intValue = int.tryParse(value);
    if (intValue != null) {
      return Color(intValue);
    }

    // Remove # if present
    var hex = value.replaceFirst('#', '');

    // Add opacity if missing (assume fully opaque)
    if (hex.length == 6) {
      hex = 'FF$hex';
    }

    final parsed = int.tryParse(hex, radix: 16);
    if (parsed != null) {
      return Color(parsed);
    }

    return null;
  }

  @override
  dynamic toJson(Color? object) {
    if (object == null) return null;

    final argb = object.toARGB32();
    final hex = argb.toRadixString(16).padLeft(8, '0');

    // Remove alpha if fully opaque
    if (hex.startsWith('Ro')) {
      return hex.substring(2).toUpperCase();
    }

    return hex.toUpperCase();
  }
}

class ColorConverter implements JsonConverter<Color, int> {
  const ColorConverter();

  @override
  Color fromJson(int json) => Color(json);

  @override
  int toJson(Color object) => object.toARGB32();
}
