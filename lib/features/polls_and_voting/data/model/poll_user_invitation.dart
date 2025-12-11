import 'package:json_annotation/json_annotation.dart';

part 'poll_user_invitation.g.dart';

@JsonSerializable()
class PollUserBaseInviatation {
    PollUserBaseInviatation({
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

    factory PollUserBaseInviatation.fromJson(Map<String, dynamic> json) => _$PollUserBaseInviatationFromJson(json);

    Map<String, dynamic> toJson() => _$PollUserBaseInviatationToJson(this);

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

    final List<PollUserInviatation>? docs;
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
class PollUserInviatation {
    PollUserInviatation({
        required this.id,
        required this.pollId,
        required this.userId,
        required this.createdAt,
        required this.updatedAt,
        required this.poll,
    });

    final String? id;
    final String? pollId;
    final String? userId;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Poll? poll;

    factory PollUserInviatation.fromJson(Map<String, dynamic> json) => _$PollUserInviatationFromJson(json);

    Map<String, dynamic> toJson() => _$PollUserInviatationToJson(this);

}

@JsonSerializable()
class Poll {
    Poll({
        required this.id,
        required this.categories,
        required this.creatorId,
        required this.isSettled,
        required this.question,
        required this.description,
        required this.url,
        required this.startDate,
        required this.endDate,
        required this.maxVotesPerUser,
        required this.pollType,
        required this.status,
        required this.pollStatus,
        required this.feePerVote,
        required this.voteCount,
        required this.numberOfVoters,
        required this.amountGenerated,
        required this.paidApproved,
        required this.rejectionReason,
        required this.isPrivate,
        required this.createdAt,
        required this.updatedAt,
        required this.deletedAt,
    });

    final String? id;
    final List<String>? categories;
    final String? creatorId;
    final bool? isSettled;
    final String? question;
    final String? description;
    final String? url;
    final DateTime? startDate;
    final DateTime? endDate;
    final int? maxVotesPerUser;
    final String? pollType;
    final String? status;
    final String? pollStatus;
    final String? feePerVote;
    final int? voteCount;
    final int? numberOfVoters;
    final String? amountGenerated;
    final bool? paidApproved;
    final dynamic rejectionReason;
    final bool? isPrivate;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final dynamic deletedAt;

    factory Poll.fromJson(Map<String, dynamic> json) => _$PollFromJson(json);

    Map<String, dynamic> toJson() => _$PollToJson(this);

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
        required this.userId,
    });

    final String? userId;

    factory AppliedFilters.fromJson(Map<String, dynamic> json) => _$AppliedFiltersFromJson(json);

    Map<String, dynamic> toJson() => _$AppliedFiltersToJson(this);

}
