import 'package:json_annotation/json_annotation.dart';

part 'create_shop_model.g.dart';

@JsonSerializable()
class CreateShopModel {
  final String name;
  final String description;
  final String address;
  final String phone;
  final String email;
  final String? logo;
  final String vendorId;
  final String lga;
  final String state;
  final String country;

  CreateShopModel({
    required this.name,
    required this.description,
    required this.address,
    required this.phone,
    required this.email,
    required this.logo,
    required this.vendorId,
    required this.lga,
    required this.state,
    required this.country,
  });

  /// Factory method to parse JSON
  factory CreateShopModel.fromJson(Map<String, dynamic> json) =>
      _$CreateShopModelFromJson(json);

  /// Convert to JSON
  Map<String, dynamic> toJson() => _$CreateShopModelToJson(this);
}
