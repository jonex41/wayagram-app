import 'dart:io';

import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/features/auth/add_business_account/vm/add_business_account_vm.dart';
import 'package:wayagram/features/shop/seller/data/model/add_product_model.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_product_response_model.dart';

class AddProductState {
  final String productName;
  final String productQuantity;
  final String productDescription;
  final String materialType;
  final String pricePerUnit;
  final String pickUpAddress;
  final String deliveryPrice;
  final String productWidth;
  final String productHeight;
  final String productDepth;
  final List<String> images;
  final String shopId;
  final bool? isWayagramDeal;
  final bool includeMeasurement;
  final bool includeDeliveryFee;
  final bool applyDiscount;
  final String productCategory;
  final Select? selectedCategory;
  final String productId;
  final bool isDeleting;
  final String productType;
  final String productCondition;
  final List<Select>? productColor;
  final String? selectedColor;
  final String pickUpOption;
  final String discountType;
  final List<Select> categories;
  final List<Select> allDiscountTypes;
  final Select? selectedDiscountType;
  List<DocType> uploadedDocuments;
  File? productImage;
  final String discountPercentage;
  final bool isLoading;
  int totalNoOfDiscountPages;
  final bool isEditMode;
  final bool isLoadingEditingMode;

  AddProductState({
    this.productName = '',
    this.productDescription = '',
    this.materialType = '',
    this.pricePerUnit = '',
    this.pickUpAddress = '',
    this.deliveryPrice = '',
    this.productQuantity = '',
    this.productCategory = '',
    this.isDeleting = false,
    this.selectedCategory,
    this.productColor = const [],
    this.selectedColor = '',
    this.productCondition = '',
    this.productId = '',
    this.productType = '',
    this.selectedDiscountType,
    this.productDepth = '',
    this.productHeight = '',
    this.productWidth = '',
    this.discountType = '',
    this.pickUpOption = '',
    this.includeMeasurement = false,
    this.applyDiscount = false,
    this.includeDeliveryFee = false,
    this.uploadedDocuments = const [],
    this.shopId = '',
    this.images = const [],
    this.totalNoOfDiscountPages = 1,
    this.productImage,
    this.categories = const [],
    this.allDiscountTypes = const [],
    this.discountPercentage = '',
    this.isLoading = false,
    this.isEditMode = false,
    this.isLoadingEditingMode = false,
    this.isWayagramDeal,
  });

  AddProductState copyWith({
    String? productName,
    String? productQuantity,
    String? productDescription,
    String? materialType,
    String? pricePerUnit,
    String? pickUpAddress,
    String? deliveryPrice,
    String? productWidth,
    String? productHeight,
    String? productDepth,
    String? stockQuantity,
    bool? isDeleting,
    String? productCategory,
    Select? selectedCategory,
    bool? isEditMode,
    List<Select>? productColor,
    String? productCondition,
    String? productType,
    String? pickUpOption,
    String? discountType,
    bool? includeMeasurement,
    bool? applyDiscount,
    bool? includeDeliveryFee,
    List<DocType>? uploadedDocuments,
    String? discountPercentage,
    List<String>? images,
    File? productImage,
    String? selectedColor,
    bool? isWayagramDeal,
    List<Select>? categories,
    List<Select>? allDiscountTypes,
    int? totalNoOfDiscountPages,
    Select? selectedDiscountType,
    bool? isLoading,
    bool? isLoadingEditingMode,
    String? productId,
    String? shopId,
  }) {
    return AddProductState(
      productName: productName ?? this.productName,
      productQuantity: productQuantity ?? this.productQuantity,
      productDescription: productDescription ?? this.productDescription,
      materialType: materialType ?? this.materialType,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      pickUpAddress: pickUpAddress ?? this.pickUpAddress,
      deliveryPrice: deliveryPrice ?? this.deliveryPrice,
      productCategory: productCategory ?? this.productCategory,
      productColor: productColor ?? this.productColor,
      productCondition: productCondition ?? this.productCondition,
      productType: productType ?? this.productType,
      productDepth: productDepth ?? this.productDepth,
      productHeight: productHeight ?? this.productHeight,
      productWidth: productWidth ?? this.productWidth,
      pickUpOption: pickUpOption ?? this.pickUpOption,
      discountType: discountType ?? this.discountType,
      includeMeasurement: includeMeasurement ?? this.includeMeasurement,
      applyDiscount: applyDiscount ?? this.applyDiscount,
      includeDeliveryFee: includeDeliveryFee ?? this.includeDeliveryFee,
      uploadedDocuments: uploadedDocuments ?? this.uploadedDocuments,
      productImage: productImage ?? this.productImage,
      shopId: shopId ?? this.shopId,
      selectedColor: selectedColor ?? this.selectedColor,
      productId: productId ?? this.productId,
      isWayagramDeal: isWayagramDeal ?? this.isWayagramDeal,
      categories: categories ?? this.categories,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      isDeleting: isDeleting ?? this.isDeleting,
      allDiscountTypes: allDiscountTypes ?? this.allDiscountTypes,
      selectedDiscountType: selectedDiscountType ?? this.selectedDiscountType,
      totalNoOfDiscountPages:
          totalNoOfDiscountPages ?? this.totalNoOfDiscountPages,
      isLoadingEditingMode: isLoadingEditingMode ?? this.isLoadingEditingMode,
      isEditMode: isEditMode ?? this.isEditMode,
      images: images ?? this.images,
    );
  }

  AddProductModel get addProductModel {
    return AddProductModel(
      name: productName,
      description: productDescription,
      stockQuantity: productQuantity,
      shopId: shopId,
      categoryId: selectedCategory!.value,
      condition: productCondition,
      price: pricePerUnit,
      options: pickUpOption,
      discountTypeId: selectedDiscountType?.value,
      height: productHeight,
      width: productWidth,
      depth: productDepth,
      color: selectedColor,
      pickupAddress: pickUpAddress,
      deliveryCharge: includeDeliveryFee,
      materialType: materialType,
      discountPercentage:
          // discountPercentage.trim().isEmpty
          //     ? selectedDiscountType != null
          //           ? selectedDiscountType!.value.trim().isEmpty
          //                 ? ''
          //                 : selectedDiscountType!.value
          //           : ''
          //     :
          discountPercentage,
      images: images,
    );
  }
}

class UpdateProductArg {
  final SellerProduct product;
  final String uniqueKey;

  UpdateProductArg({required this.uniqueKey, required this.product});
}

class AddProductArg {
  final String uniqueKey;

  AddProductArg({required this.uniqueKey});
}

class AddWayagramArg {
  final bool isWayagram;
  final String uniqueKey;

  AddWayagramArg({required this.uniqueKey, required this.isWayagram});
}
