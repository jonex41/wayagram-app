import 'package:json_annotation/json_annotation.dart';

part 'add_product_model.g.dart';

@JsonSerializable()
class AddProductModel {
  final String name;
  final String description;
  final String stockQuantity;
  final String shopId;
  final String categoryId;
  final String condition; // (New, Used)
  final String price;
  final String? color;
  final String? materialType;
  final String options; // (Delivery, Pickup, Both)
  final String? height;
  final String? width;
  final String? depth;
  final String? discountPercentage; // 1-100
  final String? pickupAddress;
  final bool? deliveryCharge;
  final List<String> images;
  final String? discountTypeId;

  AddProductModel({
    required this.name,
    required this.description,
    required this.stockQuantity,
    required this.shopId,
    required this.categoryId,
    required this.condition,
    required this.price,
    required this.options,
    required this.discountTypeId,
    required this.images,
    this.color,
    this.materialType,
    this.height,
    this.width,
    this.depth,
    this.discountPercentage,
    this.pickupAddress,
    this.deliveryCharge,
  });

  /// Factory method to parse JSON
  factory AddProductModel.fromJson(Map<String, dynamic> json) =>
      _$AddProductModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$AddProductModelToJson(this);
}
