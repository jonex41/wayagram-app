import 'package:json_annotation/json_annotation.dart';

part 'promotion_plan_response_model.g.dart';

@JsonSerializable()
class PromotionPlanResponseBase {
  PromotionPlanResponseBase({
    required this.message,
    required this.status,
    required this.statusCode,
    required this.data,
    required this.responseCode,
  });

  final String? message;
  final bool? status;
  final int? statusCode;
  final Data? data;
  final int? responseCode;

  factory PromotionPlanResponseBase.fromJson(Map<String, dynamic> json) =>
      _$PromotionPlanResponseBaseFromJson(json);

  Map<String, dynamic> toJson() => _$PromotionPlanResponseBaseToJson(this);
}

@JsonSerializable()
class Data {
  Data({
    required this.docs,
    required this.totalDocs,
    required this.limit,
    required this.page,
    required this.totalPages,
    required this.hasNextPage,
    required this.nextPage,
    required this.hasPrevPage,
    required this.prevPage,
    required this.pagingCounter,
    required this.metadata,
  });

  final List<PromotionPlanResponse>? docs;
  final int? totalDocs;
  final int? limit;
  final int? page;
  final int? totalPages;
  final bool? hasNextPage;
  final dynamic nextPage;
  final bool? hasPrevPage;
  final dynamic prevPage;
  final int? pagingCounter;
  final Metadata? metadata;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  Map<String, dynamic> toJson() => _$DataToJson(this);
}

@JsonSerializable()
class PromotionPlanResponse {
  PromotionPlanResponse({
    required this.id,
    required this.basePrice,
    required this.description,
    required this.durationDays,
    required this.name,
    required this.serviceType,
    required this.isActive,
    required this.features,
    required this.targetingOptions,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String? id;
  final String? basePrice;
  final dynamic description;
  final dynamic durationDays;
  final String? name;
  final String? serviceType;
  final bool? isActive;
  final dynamic features;
  final dynamic targetingOptions;
  final dynamic deletedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PromotionPlanResponse.fromJson(Map<String, dynamic> json) =>
      _$PromotionPlanResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PromotionPlanResponseToJson(this);
}

@JsonSerializable()
class Metadata {
  Metadata({
    required this.offset,
    required this.searchApplied,
    required this.searchFields,
    required this.appliedFilters,
  });

  final int? offset;
  final bool? searchApplied;
  final List<dynamic>? searchFields;
  final AppliedFilters? appliedFilters;

  factory Metadata.fromJson(Map<String, dynamic> json) =>
      _$MetadataFromJson(json);

  Map<String, dynamic> toJson() => _$MetadataToJson(this);
}

@JsonSerializable()
class AppliedFilters {
  AppliedFilters({required this.serviceType});

  final String? serviceType;

  factory AppliedFilters.fromJson(Map<String, dynamic> json) =>
      _$AppliedFiltersFromJson(json);

  Map<String, dynamic> toJson() => _$AppliedFiltersToJson(this);
}
