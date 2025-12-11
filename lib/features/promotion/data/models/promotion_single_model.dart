import 'package:json_annotation/json_annotation.dart';

part 'promotion_single_model.g.dart';

@JsonSerializable()
class PromotionBaseSingleModel {
  PromotionBaseSingleModel({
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

  factory PromotionBaseSingleModel.fromJson(Map<String, dynamic> json) =>
      _$PromotionBaseSingleModelFromJson(json);

  Map<String, dynamic> toJson() => _$PromotionBaseSingleModelToJson(this);
}

@JsonSerializable()
class Data {
  Data({
    required this.analyticsData,
    required this.promotion,
    required this.contentData,
    required this.views,
  });

  final AnalyticsData? analyticsData;
  final Promotion? promotion;
  final ContentData? contentData;
  final int? views;

  factory Data.fromJson(Map<String, dynamic> json) => _$DataFromJson(json);

  Map<String, dynamic> toJson() => _$DataToJson(this);
}

@JsonSerializable()
class AnalyticsData {
  AnalyticsData({
    required this.genderGroups,
    required this.ageGroups,
    required this.locationGroups,
  });

  final Map<String, dynamic>? genderGroups;
  final Map<String, dynamic>? ageGroups;
  final Map<String, dynamic>? locationGroups;

  factory AnalyticsData.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsDataFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyticsDataToJson(this);
}

@JsonSerializable()
class AgeGroups {
  AgeGroups({required this.the1824});

  @JsonKey(name: '18-24')
  final int? the1824;

  factory AgeGroups.fromJson(Map<String, dynamic> json) =>
      _$AgeGroupsFromJson(json);

  Map<String, dynamic> toJson() => _$AgeGroupsToJson(this);
}

@JsonSerializable()
class GenderGroups {
  GenderGroups({
    required this.totalMale,
    required this.totalFemale,
    required this.totalOtherGender,
    required this.totalUsers,
  });

  final int? totalMale;
  final int? totalFemale;
  final int? totalOtherGender;
  final int? totalUsers;

  factory GenderGroups.fromJson(Map<String, dynamic> json) =>
      _$GenderGroupsFromJson(json);

  Map<String, dynamic> toJson() => _$GenderGroupsToJson(this);
}

@JsonSerializable()
class LocationGroups {
  LocationGroups({required this.lagos});

  @JsonKey(name: 'Lagos')
  final int? lagos;

  factory LocationGroups.fromJson(Map<String, dynamic> json) =>
      _$LocationGroupsFromJson(json);

  Map<String, dynamic> toJson() => _$LocationGroupsToJson(this);
}

@JsonSerializable()
class ContentData {
  ContentData({
    required this.id,
    required this.userId,
    required this.categories,
    required this.groupId,
    required this.pageId,
    required this.contentType,
    required this.content,
    required this.media,
    required this.hashtags,
    required this.sourceType,
    required this.linkedServiceId,
    required this.privacy,
    required this.url,
    required this.status,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    required this.popularityScore,
    required this.isPromoted,
    required this.isReposted,
    required this.promotionExpiry,
    required this.deletedAt,
    required this.originalPostId,
    required this.isArchived,
    required this.promotedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  final String? id;
  final String? userId;
  final List<String>? categories;
  final dynamic groupId;
  final dynamic pageId;
  final String? contentType;
  final String? content;
  final List<dynamic>? media;
  final List<dynamic>? hashtags;
  final String? sourceType;
  final dynamic linkedServiceId;
  final String? privacy;
  final String? url;
  final String? status;
  final int? likeCount;
  final int? commentCount;
  final int? shareCount;
  final double? popularityScore;
  final bool? isPromoted;
  final bool? isReposted;
  final dynamic promotionExpiry;
  final dynamic deletedAt;
  final dynamic originalPostId;
  final bool? isArchived;
  final dynamic promotedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  factory ContentData.fromJson(Map<String, dynamic> json) =>
      _$ContentDataFromJson(json);

  Map<String, dynamic> toJson() => _$ContentDataToJson(this);
}

@JsonSerializable()
class User {
  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
  });

  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final dynamic profilePicture;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}

@JsonSerializable()
class Promotion {
  Promotion({
    required this.id,
    required this.userId,
    required this.planId,
    required this.contentId,
    required this.contentType,
    required this.name,
    required this.budget,
    required this.dailyBudget,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  final String? id;
  final String? userId;
  final String? planId;
  final String? contentId;
  final String? contentType;
  final String? name;
  final String? budget;
  final dynamic dailyBudget;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? status;
  final Metadata? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Promotion.fromJson(Map<String, dynamic> json) =>
      _$PromotionFromJson(json);

  Map<String, dynamic> toJson() => _$PromotionToJson(this);
}

@JsonSerializable()
class Metadata {
  Metadata({required this.transactionId});

  final String? transactionId;

  factory Metadata.fromJson(Map<String, dynamic> json) =>
      _$MetadataFromJson(json);

  Map<String, dynamic> toJson() => _$MetadataToJson(this);
}
