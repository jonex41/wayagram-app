import 'package:wayagram/shared/features/user/models/user_details_model.dart';
import 'package:wayagram/shared/model/base_model.dart';

class MomentResponseModel {
  final String message;
  final bool status;
  final int statusCode;
  final ResponseData data;

  MomentResponseModel({
    required this.message,
    required this.status,
    required this.statusCode,
    required this.data,
  });

  factory MomentResponseModel.fromJson(Map<String, dynamic> json) {
    return MomentResponseModel(
      message: json['message'],
      status: json['status'],
      statusCode: json['statusCode'],
      data: ResponseData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'status': status,
      'statusCode': statusCode,
      'data': data.toJson(),
    };
  }
}

class ResponseData {
  final List<MomentData> docs;
  final int totalDocs;
  final int limit;
  final int page;
  final int totalPages;
  final bool hasNextPage;
  final int? nextPage;
  final bool hasPrevPage;
  final int? prevPage;
  final int pagingCounter;

  ResponseData({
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
  });

  factory ResponseData.fromJson(Map<String, dynamic> json) {
    return ResponseData(
      docs: (json['docs'] as List)
          .map((doc) => MomentData.fromJson(doc))
          .toList(),
      totalDocs: json['totalDocs'],
      limit: json['limit'],
      page: json['page'],
      totalPages: json['totalPages'],
      hasNextPage: json['hasNextPage'],
      nextPage: json['nextPage'],
      hasPrevPage: json['hasPrevPage'],
      prevPage: json['prevPage'],
      pagingCounter: json['pagingCounter'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docs': docs.map((doc) => doc.toJson()).toList(),
      'totalDocs': totalDocs,
      'limit': limit,
      'page': page,
      'totalPages': totalPages,
      'hasNextPage': hasNextPage,
      'nextPage': nextPage,
      'hasPrevPage': hasPrevPage,
      'prevPage': prevPage,
      'pagingCounter': pagingCounter,
    };
  }
}

class MomentData extends BaseModel<MomentData> {
  final String id;
  final String userId;
  final String name;
  final String? image;
  final String contentType;
  final String content;
  final String? color;
  final String? fontType;
  final String? caption;
  final String? thumbnail;
  final int totalViews;
  final int totalLikes;
  final int totalComments;
  final bool active;
  final bool isDeleted;
  final DateTime expiresAt;
  final String version;
  final UserDetailsModel? user;
  final DateTime createdAt;
  final DateTime updatedAt;

  MomentData({
    required this.id,
    required this.userId,
    required this.name,
    required this.image,
    required this.contentType,
    required this.content,
    this.caption,
    this.color,
    this.user,
    this.fontType,
    this.thumbnail,
    required this.totalViews,
    required this.totalLikes,
    required this.totalComments,
    required this.active,
    required this.isDeleted,
    required this.expiresAt,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MomentData.fromJson(Map<String, dynamic> json) {
    return MomentData(
      id: json['id'],
      userId: json['userId'],
      name: json['name'],
      image: json['image'],
      user: json["user"] == null
          ? null
          : UserDetailsModel.fromJson(json["user"]),
      contentType: json['contentType'],
      content: json['content'],
      caption: json['caption'],
      color: json['color'],
      totalViews: json['totalViews'],
      totalLikes: json['totalLikes'],
      totalComments: json['totalComments'],
      active: json['active'],
      isDeleted: json['isDeleted'],
      fontType: json['fontType'],
      thumbnail: json['thumbnail'],
      expiresAt:
          json['expiresAt'] != null && json['expiresAt'].toString().isNotEmpty
          ? DateTime.parse(json['expiresAt'])
          : DateTime.now(),
      version: json['_v'],
      createdAt:
          json['createdAt'] != null && json['createdAt'].toString().isNotEmpty
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt:
          json['updatedAt'] != null && json['updatedAt'].toString().isNotEmpty
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'image': image,
      'user': user,
      'contentType': contentType,
      'content': content,
      'caption': caption,
      'totalViews': totalViews,
      'color': color,
      'fontType': fontType,
      'totalLikes': totalLikes,
      'totalComments': totalComments,
      'thumbnail': thumbnail,
      'active': active,
      'isDeleted': isDeleted,
      'expiresAt': expiresAt.toIso8601String(),
      '_v': version,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  MomentData copyWith({
    String? id,
    String? userId,
    String? name,
    String? image,
    String? contentType,
    String? content,
    String? caption,
    String? color,
    String? fontType,
    String? thumbnail,
    UserDetailsModel? user,
    int? totalViews,
    int? totalLikes,
    int? totalComments,
    bool? active,
    bool? isDeleted,
    DateTime? expiresAt,
    String? version,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MomentData(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      image: image ?? this.image,
      user: user ?? this.user,
      contentType: contentType ?? this.contentType,
      content: content ?? this.content,
      caption: caption ?? this.caption,
      color: color ?? this.color,
      fontType: fontType ?? this.fontType,
      totalViews: totalViews ?? this.totalViews,
      totalLikes: totalLikes ?? this.totalLikes,
      totalComments: totalComments ?? this.totalComments,
      thumbnail: thumbnail ?? this.thumbnail,
      active: active ?? this.active,
      isDeleted: isDeleted ?? this.isDeleted,
      expiresAt: expiresAt ?? this.expiresAt,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, dynamic> toMap() => {'caption': caption, 'content': content};
}
