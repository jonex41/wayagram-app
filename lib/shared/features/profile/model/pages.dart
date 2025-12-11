import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';
import 'package:wayagram/shared/model/base_model.dart';

part 'pages.g.dart';

@JsonSerializable()
class PageModel extends BaseModel<PageModel>{
  final String id;
  final int followerCount;
  final String ownerId;
  final String name;
  final String description;
  final bool? isPublic;
  final bool? everyoneCanComment;
  final bool? adminsCanCreate;
  final String? coverImage;
  final List<String>? categories;
  final String? url;
  final String? profileImage;
  final DateTime? deletedAt;
  final UserDetailsModel? owner;
  @JsonKey(name: "createdAt")
  final DateTime? aCreatedAt;
  @JsonKey(name: "updatedAt")
  final DateTime? aUpdatedAt;
  @JsonKey(name: "created_at")
  final DateTime? bCreatedAt;
  @JsonKey(name: "updated_at")
  final DateTime? bUpdatedAt;

  PageModel({
    required this.id,
    required this.followerCount,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.isPublic,
    required this.adminsCanCreate,
    required this.everyoneCanComment,
    required this.coverImage,
    required this.categories,
    required this.url,
    required this.profileImage,
    required this.deletedAt,
    required this.aCreatedAt,
    required this.aUpdatedAt,
    required this.bCreatedAt,
    required this.bUpdatedAt,
    required this.owner,
  });

  int get engagementCount => followerCount;

  DateTime get createdAt => aCreatedAt ?? bCreatedAt!;
  DateTime get updatedAt => aUpdatedAt ?? bUpdatedAt!;

  factory PageModel.fromJson(Map<String, dynamic> json) => _$PageModelFromJson(json);
  Map<String, dynamic> toJson() => _$PageModelToJson(this);

  @override
  Map<String, dynamic> toMap() => {
    "name": name,
    "description": description
  };
}
