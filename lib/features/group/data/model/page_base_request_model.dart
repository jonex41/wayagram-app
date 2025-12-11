
class PageFollowRequestModel {
    PageFollowRequestModel({
        required this.id,
        required this.pageId,
        required this.followerId,
        required this.status,
        required this.followedAt,
        required this.createdAt,
        required this.updatedAt,
        required this.page,
        required this.user,
    });

    final String? id;
    final String? pageId;
    final String? followerId;
    final String? status;
    final DateTime? followedAt;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Page? page;
    final User? user;

    factory PageFollowRequestModel.fromJson(Map<String, dynamic> json){ 
        return PageFollowRequestModel(
            id: json["id"],
            pageId: json["pageId"],
            followerId: json["followerId"],
            status: json["status"],
            followedAt: DateTime.tryParse(json["followedAt"] ?? ""),
            createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
            updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
            page: json["page"] == null ? null : Page.fromJson(json["page"]),
            user: json["user"] == null ? null : User.fromJson(json["user"]),
        );
    }

}

class Page {
    Page({
        required this.id,
        required this.followerCount,
        required this.ownerId,
        required this.name,
        required this.description,
        required this.isPublic,
        required this.isOpen,
        required this.adminsCanCreate,
        required this.coverImage,
        required this.categories,
        required this.url,
        required this.profileImage,
        required this.everyoneCanComment,
        required this.hashtags,
        required this.deletedAt,
        required this.suspendedAt,
        required this.createdAt,
        required this.updatedAt,
    });

    final String? id;
    final int? followerCount;
    final String? ownerId;
    final String? name;
    final String? description;
    final bool? isPublic;
    final bool? isOpen;
    final bool? adminsCanCreate;
    final String? coverImage;
    final List<String> categories;
    final String? url;
    final String? profileImage;
    final bool? everyoneCanComment;
    final List<dynamic> hashtags;
    final dynamic deletedAt;
    final dynamic suspendedAt;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory Page.fromJson(Map<String, dynamic> json){ 
        return Page(
            id: json["id"],
            followerCount: json["followerCount"],
            ownerId: json["ownerId"],
            name: json["name"],
            description: json["description"],
            isPublic: json["isPublic"],
            isOpen: json["isOpen"],
            adminsCanCreate: json["adminsCanCreate"],
            coverImage: json["coverImage"],
            categories: json["categories"] == null ? [] : List<String>.from(json["categories"]!.map((x) => x)),
            url: json["url"],
            profileImage: json["profileImage"],
            everyoneCanComment: json["everyoneCanComment"],
            hashtags: json["hashtags"] == null ? [] : List<dynamic>.from(json["hashtags"]!.map((x) => x)),
            deletedAt: json["deletedAt"],
            suspendedAt: json["suspendedAt"],
            createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
            updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
        );
    }

}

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
    final String? profilePicture;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory User.fromJson(Map<String, dynamic> json){ 
        return User(
            id: json["id"],
            firstName: json["firstName"],
            lastName: json["lastName"],
            email: json["email"],
            profilePicture: json["profilePicture"],
            createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
            updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
        );
    }

}

class Metadata {
    Metadata({
        required this.offset,
        required this.searchApplied,
        required this.searchFields,
        required this.appliedFilters,
        required this.appliedDateRanges,
    });

    final int? offset;
    final bool? searchApplied;
    final List<dynamic> searchFields;
    final AppliedFilters? appliedFilters;
    final List<AppliedDateRange> appliedDateRanges;

    factory Metadata.fromJson(Map<String, dynamic> json){ 
        return Metadata(
            offset: json["offset"],
            searchApplied: json["searchApplied"],
            searchFields: json["searchFields"] == null ? [] : List<dynamic>.from(json["searchFields"]!.map((x) => x)),
            appliedFilters: json["appliedFilters"] == null ? null : AppliedFilters.fromJson(json["appliedFilters"]),
            appliedDateRanges: json["appliedDateRanges"] == null ? [] : List<AppliedDateRange>.from(json["appliedDateRanges"]!.map((x) => AppliedDateRange.fromJson(x))),
        );
    }

}

class AppliedDateRange {
    AppliedDateRange({
        required this.field,
    });

    final String? field;

    factory AppliedDateRange.fromJson(Map<String, dynamic> json){ 
        return AppliedDateRange(
            field: json["field"],
        );
    }

}

class AppliedFilters {
    AppliedFilters({
        required this.pageId,
        required this.status,
    });

    final String? pageId;
    final Status? status;

    factory AppliedFilters.fromJson(Map<String, dynamic> json){ 
        return AppliedFilters(
            pageId: json["pageId"],
            status: json["status"] == null ? null : Status.fromJson(json["status"]),
        );
    }

}

class Status {
    Status({required this.json});
    final Map<String,dynamic> json;

    factory Status.fromJson(Map<String, dynamic> json){ 
        return Status(
        json: json
        );
    }

}
