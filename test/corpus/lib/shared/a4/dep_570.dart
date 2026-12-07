import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@freezed
abstract class CategoryDetailModel with _$CategoryDetailModel {
  const factory CategoryDetailModel({
    required int id,
    required String title,
    required int amount,
    @ColorConverter() required Color color,
    PriceTierModel? priceTier,
    @Default(false) bool isFollowing,
    Map<String, dynamic>? metadata,
  }) = _CategoryDetailModel;

  const CategoryDetailModel._();

  factory CategoryDetailModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryDetailModelFromJson(json);
}
