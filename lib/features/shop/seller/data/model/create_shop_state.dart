import 'dart:io';

import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/features/shop/seller/data/model/create_shop_model.dart';
import 'package:wayagram/features/shop/seller/data/model/shop_response_model.dart';

class CreateShopState {
  final bool isLoading;
  final String phone;
  final String address;
  final String email;
  final String description;
  final String name;
  final String? logo;
  final File? image;
  final String vendorId;
  final String lga;
  final String state;
  final List<Select> lgas;
  final List<Select> states;
  final bool isEditingMode;
  final String? url;
  final String shopId;

  CreateShopState({
    this.isLoading = false,
    this.phone = '',
    this.address = '',
    this.email = '',
    this.description = '',
    this.name = '',
    this.image,
    this.logo,
    this.lga = '',
    this.state = '',
    this.states = const [],
    this.lgas = const [],
    this.shopId = "",
    this.isEditingMode = false,
    this.url,
    this.vendorId = '',
  });

  CreateShopState copyWith(
      {bool? isLoading,
      String? phone,
      String? address,
      String? email,
      String? description,
      String? name,
      String? lga,
      String? state,
      List<Select>? states,
      List<Select>? lgas,
      bool? isEditingMode,
      String? logo,
      String? url,
      File? image,
      String? vendorId,
      String? shopId}) {
    return CreateShopState(
      isLoading: isLoading ?? this.isLoading,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      description: description ?? this.description,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      image: image ?? this.image,
      vendorId: vendorId ?? this.vendorId,
      lga: lga ?? this.lga,
      state: state ?? this.state,
      states: states ?? this.states,
      url: url ?? this.url,
      isEditingMode: isEditingMode ?? this.isEditingMode,
      lgas: lgas ?? this.lgas,
      shopId: shopId ?? this.shopId,
    );
  }

  CreateShopModel get createShopModel {
    return CreateShopModel(
      phone: phone,
      address: address,
      email: email,
      description: description,
      name: name,
      logo: logo,
      vendorId: vendorId,
      state: state,
      lga: lga,
      country: "Nigeria",
    );
  }
}

class UpdateShopArg {
  final ShopData singleShop;

  UpdateShopArg({required this.singleShop});
}
