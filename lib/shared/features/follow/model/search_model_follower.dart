import 'package:json_annotation/json_annotation.dart';
import 'package:wayagram/shared/features/follow/model/default.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';

part 'search_model_follower.g.dart';

@JsonSerializable()
class SearchModelFollower {
  final String id;
  final String firstName;
  final String lastName;
  final String bio;
  final String userName;
  final String email;
  final UserDetailsModel? user;

  final String followerId;
  final String followingId;
  final bool followedBack;
  final FollowRelationship status;

  final String? profilePicture;
  final DateTime createdAt;
  final DateTime updatedAt;

  SearchModelFollower({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.bio,
    required this.user,
    required this.userName,
    required this.followerId,
    required this.followingId,
    required this.followedBack,
    required this.status,
    required this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullname => "$firstName $lastName";

  factory SearchModelFollower.fromJson(Map<String, dynamic> json) =>
      _$SearchModelFollowerFromJson(json);
  Map<String, dynamic> toJson() => _$SearchModelFollowerToJson(this);
}
