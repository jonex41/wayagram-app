import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/features/shop/seller/data/model/pagination_model.dart';

part 'category_response_model.g.dart';

@JsonSerializable()
class CategoryResponseModel {
  final String message;
  final bool status;
  final int statusCode;
  final CategoryResponseData? data;

  CategoryResponseModel({
    required this.message,
    required this.status,
    required this.statusCode,
    this.data,
  });

  factory CategoryResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryResponseModelToJson(this);
}

@JsonSerializable()
class CategoryResponseData {
  @JsonKey(name: 'data')
  final List<CategoryData> categories;
  final Pagination? pagination;

  CategoryResponseData({
    required this.categories,
    this.pagination,
  });

  factory CategoryResponseData.fromJson(Map<String, dynamic> json) =>
      _$CategoryResponseDataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryResponseDataToJson(this);
}

@JsonSerializable()
class CategoryData {
  final String? id;
  final String? name;
  final String? image;
  final String? description;
  final String? parentCategoryId;
  final bool? isDeleted;
  @JsonKey(name: '_v')
  final String? version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CategoryData({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    this.parentCategoryId,
    required this.isDeleted,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) =>
      _$CategoryDataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryDataToJson(this);
}

class SelectTypePaginatedResult {
  final List<Select> items;
  final int totalPages;

  SelectTypePaginatedResult({
    required this.items,
    required this.totalPages,
  });
}
