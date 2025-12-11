import 'package:json_annotation/json_annotation.dart';

part 'poll_all_invitation.g.dart';

@JsonSerializable()
class PollAllBaseInviatation {
    PollAllBaseInviatation({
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

    factory PollAllBaseInviatation.fromJson(Map<String, dynamic> json) => _$PollAllBaseInviatationFromJson(json);

    Map<String, dynamic> toJson() => _$PollAllBaseInviatationToJson(this);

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

    final List<PollAllInviatation>? docs;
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
class PollAllInviatation {
    PollAllInviatation({
        required this.id,
        required this.pollId,
        required this.userId,
        required this.createdAt,
        required this.updatedAt,
        required this.userData,
        required this.pollVotes,
    });

    final String? id;
    final String? pollId;
    final String? userId;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    @JsonKey(name: 'user_data') 
    final UserData? userData;
    final int? pollVotes;

    factory PollAllInviatation.fromJson(Map<String, dynamic> json) => _$PollAllInviatationFromJson(json);

    Map<String, dynamic> toJson() => _$PollAllInviatationToJson(this);

}

@JsonSerializable()
class UserData {
    UserData({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.username,
        required this.email,
        required this.profilePicture,
        required this.createdAt,
        required this.updatedAt,
    });

    final String? id;
    final String? firstName;
    final String? lastName;
    final dynamic username;
    final String? email;
    final String? profilePicture;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);

    Map<String, dynamic> toJson() => _$UserDataToJson(this);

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

    factory Metadata.fromJson(Map<String, dynamic> json) => _$MetadataFromJson(json);

    Map<String, dynamic> toJson() => _$MetadataToJson(this);

}

@JsonSerializable()
class AppliedFilters {
    AppliedFilters({
        required this.pollId,
    });

    final String? pollId;

    factory AppliedFilters.fromJson(Map<String, dynamic> json) => _$AppliedFiltersFromJson(json);

    Map<String, dynamic> toJson() => _$AppliedFiltersToJson(this);

}
