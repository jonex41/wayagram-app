import 'dart:io';

import 'package:wayagram/features/group/data/model/join_request_model.dart';
import 'package:wayagram/features/group/data/model/page_base_request_model.dart';
import 'package:wayagram/features/pages/data/model/get_page_member_model.dart';
import 'package:wayagram/features/pages/data/model/page_follower_model.dart';
import 'package:wayagram/features/pages/data/model/page_invitation_model.dart';
import 'package:wayagram/features/pages/data/model/page_media_model.dart';
import 'package:wayagram/features/post/model/fetch_comment.dart';
import 'package:wayagram/features/post/model/get_all_post.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';
import 'package:wayagram/shared/model/media_upload_model.dart';

import '../../../core/data/model/model.dart';
import '../../post/model/share_model.dart';

class PageState {
  final List<PostImage> images;
  final List<PostModel>? fetchAllPostData;
  final List<PostModel>? getAllPost;
  final List<GetAllPostDocs>? getAllPagePost;
  final List<CommentModel>? comments;
  final List<Select> categories;
  final List<PageFollowerDocs>? pageFollowerDocs;
  List<PageInvitationModelDocs>? pageInvitationModelDocs;
  List<PageMediaModelDocs>? pageMediaModelDocs;
  final num? postCount;
  final String category;
  final GetAllPost? allPostData;
  List<PageModel>? recommendedPages;
  List<PageModel>? allPageModelDocs;
  List<GetPageMemberDocs>? getPageMemberDocs;
  List<PostModel>? pagePopularPostDocs;
  final MediaUploadData? data;
  List<dynamic>? docs;
  final ShareModelData? shareModelData;
  final String? foundUserId;
  final String roleType;
  final bool isFocused;
  final bool isLoading;
  final bool isReportingPage;
  final bool isReportingPost;
  final bool openToEveryone;
  final bool adminCanCreate;
  final bool comment;
  final bool isAdmin;
  List<PageFollowRequestModel>? joinRequestDocs;

  //? If this has more posts, continue.
  bool get hasMorePosts => allPostData?.data?.hasNextPage ?? true;

  PageState({
    this.roleType = '',
    this.foundUserId,
    this.isFocused = false,
    this.isLoading = false,
    this.isReportingPage = false,
    this.isReportingPost = false,
    this.openToEveryone = false,
    this.adminCanCreate = false,
    this.comment = false,
    this.postCount,
    this.images = const [],
    this.fetchAllPostData = const [],
    this.comments = const [],
    this.pageMediaModelDocs = const [],
    this.pageFollowerDocs = const [],
    this.pagePopularPostDocs = const [],
    this.pageInvitationModelDocs = const [],
    this.getAllPost = const [],
    this.docs = const [],
    this.category = '',
    this.categories = const [],
    this.allPageModelDocs = const [],
    this.getPageMemberDocs = const [],
    this.recommendedPages = const [],
    this.getAllPagePost = const [],
    this.data,
    this.allPostData,
    this.shareModelData,
    this.isAdmin = false,
    this.joinRequestDocs=const[],
  });

  PageState copyWith({
    String? pageName,
    String? pageDescription,
    String? content,
    String? username,
    String? foundUserId,
    String? roleType,
    List<Select>? categories,
    List<PageFollowerDocs>? pageFollowerDocs,
    List<PostImage>? images,
    List<GetAllPostDocs>? getAllPagePost,
    List<PostModel>? fetchAllPostData,
    List<PageMediaModelDocs>? pageMediaModelDocs,
    List<PageInvitationModelDocs>? pageInvitationModelDocs,
    List<PostModel>? getAllPost,
    List<PageModel>? recommendedPages,
    List<PageModel>? allPageModelDocs,
    List<GetPageMemberDocs>? getPageMemberDocs,
    List<PostModel>? pagePopularPostDocs,
    List<CommentModel>? comments,
    List<PageFollowRequestModel>? joinRequestDocs,
    String? category,
    bool? openToEveryone,
    bool? adminCanCreate,
    bool? comment,
    List<dynamic>? docs,
    MediaUploadData? data,
    num? postCount,
    ShareModelData? shareModelData,
    GetAllPost? allPostData,
    bool? isFocused,
    bool? isLoading,
    bool? isReportingPage,
    bool? isReportingPost,
    bool? isAdmin,
  }) {
    return PageState(
      roleType: roleType ?? this.roleType,
      isAdmin: isAdmin ?? this.isAdmin,
      getAllPagePost: getAllPagePost ?? this.getAllPagePost,
      foundUserId: foundUserId ?? this.foundUserId,
      images: images ?? this.images,
      data: data ?? this.data,
      category: category ?? this.category,
      categories: categories ?? this.categories,
      joinRequestDocs: joinRequestDocs ?? this.joinRequestDocs,
      pageMediaModelDocs: pageMediaModelDocs ?? this.pageMediaModelDocs,
      pageInvitationModelDocs:
          pageInvitationModelDocs ?? this.pageInvitationModelDocs,
      pageFollowerDocs: pageFollowerDocs ?? this.pageFollowerDocs,
      postCount: postCount ?? this.postCount,
      recommendedPages: recommendedPages ?? this.recommendedPages,
      shareModelData: shareModelData ?? this.shareModelData,
      fetchAllPostData: fetchAllPostData ?? this.fetchAllPostData,
      getAllPost: getAllPost ?? this.getAllPost,
      allPageModelDocs: allPageModelDocs ?? this.allPageModelDocs,
      comments: comments ?? this.comments,
      pagePopularPostDocs: pagePopularPostDocs ?? this.pagePopularPostDocs,
      docs: docs ?? this.docs,
      allPostData: allPostData ?? this.allPostData,
      getPageMemberDocs: getPageMemberDocs ?? this.getPageMemberDocs,
      isFocused: isFocused ?? this.isFocused,
      isLoading: isLoading ?? this.isLoading,
      isReportingPage: isReportingPage ?? this.isReportingPage,
      isReportingPost: isReportingPost ?? this.isReportingPost,
      openToEveryone: openToEveryone ?? this.openToEveryone,
      adminCanCreate: adminCanCreate ?? this.adminCanCreate,
      comment: comment ?? this.comment,
    );
  }
}

class PostImage {
  final File? image;

  PostImage({this.image});

  PostImage copyWith({File? image}) {
    return PostImage(image: image ?? this.image);
  }
}

const pageReport = [
  "Spam or misleading content",
  "Inappropriate_Content",
  "Fraudulent_activity",
  "Violates_terms_and_conditions",
  "other"
];
