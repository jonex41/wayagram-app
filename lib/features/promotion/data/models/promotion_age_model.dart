import 'package:json_annotation/json_annotation.dart';

part 'promotion_age_model.g.dart';

@JsonSerializable()
class PromotionAgeRangeBase {
    PromotionAgeRangeBase({
        required this.message,
        required this.status,
        required this.statusCode,
        required this.data,
        required this.responseCode,
    });

    final String? message;
    final bool? status;
    final int? statusCode;
    final List<PromotionAgeRange>? data;
    final int? responseCode;

    factory PromotionAgeRangeBase.fromJson(Map<String, dynamic> json) => _$PromotionAgeRangeBaseFromJson(json);

    Map<String, dynamic> toJson() => _$PromotionAgeRangeBaseToJson(this);

}

@JsonSerializable()
class PromotionAgeRange {
    PromotionAgeRange({
        required this.id,
        required this.range,
        required this.createdAt,
        required this.updatedAt,
    });

    final int? id;
    final String? range;
    final String? createdAt;
    final String? updatedAt;

    factory PromotionAgeRange.fromJson(Map<String, dynamic> json) => _$PromotionAgeRangeFromJson(json);

    Map<String, dynamic> toJson() => _$PromotionAgeRangeToJson(this);

}
