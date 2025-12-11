import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/core/utils/string_extension.dart';

part 'user_details_model.g.dart';

enum UserAccountType {
  @JsonValue("PERSONAL")
  personal._("PERSONAL"),

  @JsonValue("BUSINESS")
  business._("BUSINESS");

  final String name;
  const UserAccountType._(this.name);
}

@JsonSerializable()
class UserRole {
  final String? name;

  UserRole({required this.name});

  factory UserRole.fromJson(Map<String, dynamic> json) =>
      _$UserRoleFromJson(json);

  Map<String, dynamic> toJson() => _$UserRoleToJson(this);
}

@JsonSerializable(createFactory: false)
class UserDetailsModel {
  final String id;
  final String? phoneNumber;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? address;
  final String? passwordHash;
  final String? city;
  final String? lga;
  final String? state;
  final String? country;
  final String? countryCode;
  final String? postalCode;
  final String? middleName;
  final DateTime? dateOfBirth;
  final bool? twoFactorEnabled;
  final String? profilePicture;
  final String? fcmToken;
  final bool? emailVerified;
  final bool? phoneVerified;
  final String? accountStatus;
  final bool? tcAgreement;
  final bool? policyAgreement;
  final DateTime? emailVerifiedDate;
  final String? deletedAt;
  final String? roleId;
  final String? accountTypeId;

  @JsonKey(name: '_v')
  final String? v;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final UserAccountType? accountType;

  UserDetailsModel({
    required this.id,
    required this.phoneNumber,
    required this.email,
    required this.passwordHash,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.countryCode,
    required this.middleName,
    required this.dateOfBirth,
    required this.twoFactorEnabled,
    required this.profilePicture,
    required this.fcmToken,
    required this.emailVerified,
    required this.phoneVerified,
    required this.accountStatus,
    required this.tcAgreement,
    required this.policyAgreement,
    required this.emailVerifiedDate,
    required this.deletedAt,
    required this.roleId,
    required this.accountTypeId,
    required this.v,
    required this.createdAt,
    required this.updatedAt,
    required this.accountType,
    required this.lga,
    required this.postalCode,
  });

  String get fullname =>
      "${firstName?.capitalizeFirst} ${lastName?.capitalizeFirst}";

  String get initials =>
      "${firstName?[0].toUpperCase()}${lastName?[0].toUpperCase()}";

  factory UserDetailsModel.fromJson(Map<String, dynamic> json) {
    return UserDetailsModel(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] == null
          ? null
          : json['phoneNumber'] as String?,
      email: json['email'] == null ? null : json['email'] as String?,
      passwordHash: json['passwordHash'] == null
          ? null
          : json['passwordHash'] as String?,
      firstName: json['firstName'] == null
          ? null
          : json['firstName'] as String?,
      lastName: json['lastName'] == null ? null : json['lastName'] as String?,
      gender: json['gender'] == null ? null : json['gender'] as String?,
      address: json['address'] == null ? null : json['address'] as String?,
      city: json['city'] == null ? null : json['city'] as String?,
      state: json['state'] == null ? null : json['state'] as String?,
      country: json['country'] == null ? null : json['country'] as String?,
      countryCode: json['countryCode'] == null
          ? null
          : json['countryCode'] as String?,
      middleName: json['middleName'] == null
          ? null
          : json['middleName'] as String?,
      dateOfBirth: json['dateOfBirth'] == null
          ? null
          : DateTime.parse(json['dateOfBirth'] as String),
      twoFactorEnabled: json['twoFactorEnabled'] == null
          ? null
          : json['twoFactorEnabled'] as bool?,
      profilePicture: json['profilePicture'] == null
          ? null
          : json['profilePicture'] as String?,
      fcmToken: json['fcmToken'] == null ? null : json['fcmToken'] as String?,
      emailVerified: json['emailVerified'] == null
          ? null
          : json['emailVerified'] as bool?,
      phoneVerified: json['phoneVerified'] == null
          ? null
          : json['phoneVerified'] as bool?,
      accountStatus: json['accountStatus'] == null
          ? null
          : json['accountStatus'] as String?,
      tcAgreement: json['tcAgreement'] == null
          ? null
          : json['tcAgreement'] as bool?,
      policyAgreement: json['policyAgreement'] == null
          ? null
          : json['policyAgreement'] as bool?,
      emailVerifiedDate: json['emailVerifiedDate'] == null
          ? null
          : DateTime.parse(json['emailVerifiedDate'] as String),
      deletedAt: json['deletedAt'] == null
          ? null
          : json['deletedAt'] as String?,
      roleId: json['roleId'] == null ? null : json['roleId'] as String?,
      accountTypeId: json['accountTypeId'] == null
          ? null
          : json['accountTypeId'] as String?,
      v: json['_v'] == null ? null : json['_v'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      accountType: json['accountType'] is Map<String, dynamic>
          ? $enumDecodeNullable(
              _$UserAccountTypeEnumMap,
              UserRole.fromJson(json['accountType']).name,
            )
          : $enumDecodeNullable(_$UserAccountTypeEnumMap, json['accountType']),
      lga: json['lga'] == null ? null : json['lga'] as String?,
      postalCode: json['postalCode'] == null
          ? null
          : json['postalCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$UserDetailsModelToJson(this);

  UserDetailsModel copyWith({
    String? id,
    String? phoneNumber,
    String? email,
    String? firstName,
    String? lastName,
    String? gender,
    String? address,
    String? passwordHash,
    String? city,
    String? lga,
    String? state,
    String? country,
    String? countryCode,
    String? postalCode,
    String? middleName,
    DateTime? dateOfBirth,
    bool? twoFactorEnabled,
    String? profilePicture,
    String? fcmToken,
    bool? emailVerified,
    bool? phoneVerified,
    String? accountStatus,
    bool? tcAgreement,
    bool? policyAgreement,
    DateTime? emailVerifiedDate,
    String? deletedAt,
    String? roleId,
    String? accountTypeId,
    String? v,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? role,
    UserAccountType? accountType,
  }) {
    return UserDetailsModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      passwordHash: passwordHash ?? this.passwordHash,
      city: city ?? this.city,
      lga: lga ?? this.lga,
      state: state ?? this.state,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
      postalCode: postalCode ?? this.postalCode,
      middleName: middleName ?? this.middleName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      profilePicture: profilePicture ?? this.profilePicture,
      fcmToken: fcmToken ?? this.fcmToken,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      accountStatus: accountStatus ?? this.accountStatus,
      tcAgreement: tcAgreement ?? this.tcAgreement,
      policyAgreement: policyAgreement ?? this.policyAgreement,
      emailVerifiedDate: emailVerifiedDate ?? this.emailVerifiedDate,
      deletedAt: deletedAt ?? this.deletedAt,
      roleId: roleId ?? this.roleId,
      accountTypeId: accountTypeId ?? this.accountTypeId,
      v: v ?? this.v,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      accountType: accountType ?? this.accountType,
    );
  }
}

@JsonSerializable()
class SocialProfileModel {
  final String? id;
  final String? userId;
  final String? avatar;
  final String? coverImage;
  final String? bio;
  final String? username;
  final String? displayName;
  final bool? isPublic;
  final bool? isBanned;
  final DateTime? deletedAt;
  final bool? simulatedUser;
  final bool? isMuted;
  final String? referenceCode;
  final dynamic referredBy;
  final String? streamKey;
  final bool? hasFollowedAll;

  SocialProfileModel({
    required this.id,
    required this.userId,
    required this.avatar,
    required this.coverImage,
    required this.bio,
    required this.username,
    required this.displayName,
    required this.isPublic,
    required this.isBanned,
    required this.deletedAt,
    required this.simulatedUser,
    required this.isMuted,
    required this.referenceCode,
    required this.referredBy,
    required this.streamKey,
    required this.hasFollowedAll,
    required this.v,
    required this.createdAt,
    required this.updatedAt,
  });

  @JsonKey(name: '_v')
  final String? v;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory SocialProfileModel.fromJson(Map<String, dynamic> json) =>
      _$SocialProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$SocialProfileModelToJson(this);
}

@JsonSerializable()
class BusinessDetailsModel {
  final String? id;
  final String? userId;
  final String? name;
  final String? businessTypeId;
  final String? contactEmail;
  final String? contactPhone;
  final String? description;
  final String? logoUrl;
  final String? businessId;
  final String? websiteUrl;
  final String? address;
  final String? city;
  final String? lga;
  final String? state;
  final String? country;
  final bool? isActive;
  final DateTime? verifiedAt;
  final DateTime? deletedAt;
  @JsonKey(name: '_v')
  final String? version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BusinessDetailsModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.businessTypeId,
    this.contactEmail,
    this.contactPhone,
    this.description,
    this.logoUrl,
    required this.businessId,
    this.websiteUrl,
    required this.address,
    required this.city,
    required this.lga,
    required this.state,
    required this.country,
    required this.isActive,
    this.verifiedAt,
    this.deletedAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$BusinessDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$BusinessDetailsModelToJson(this);
}
