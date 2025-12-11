import 'package:wayagram/shared/features/profile/model/pages.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';

class PageState {
  final List<PageModel> createdPages;
  final List<PageModel> followedPages;
  final List<PostModel> popularPosts;
  final List<PageModel> pageMembers;
  final List<PostModel> latestPosts;
  final List<PostModel> recentPosts;
  final bool isLoading;
  final int createdPage;
  final int followedPage;
  final bool hasMoreCreatedPages;
  final bool hasMoreFollowedPages;
  final int totalCreatedPages;
  final int totalJoinedPages;
  final String? error;

  const PageState({
    this.createdPages = const [],
    this.followedPages = const [],
    this.popularPosts = const [],
    this.pageMembers = const [],
    this.latestPosts = const [],
    this.recentPosts = const [],
    this.isLoading = false,
    this.createdPage = 1,
    this.followedPage = 1,
    this.hasMoreCreatedPages = true,
    this.hasMoreFollowedPages = true,
    this.totalCreatedPages = 0,
    this.totalJoinedPages = 0,
    this.error,
  });

  PageState copyWith({
    List<PageModel>? createdPages,
    List<PageModel>? followedPages,
    List<PostModel>? popularPosts,
    List<PageModel>? pageMembers,
    List<PostModel>? latestPosts,
    List<PostModel>? recentPosts,
    bool? isLoading,
    int? createdPage,
    int? followedPage,
    bool? hasMoreCreatedPages,
    bool? hasMoreFollowedPages,
    int? totalCreatedPages,
    int? totalJoinedPages,
    String? error,
  }) {
    return PageState(
      createdPages: createdPages ?? this.createdPages,
      followedPages: followedPages ?? this.followedPages,
      popularPosts: popularPosts ?? this.popularPosts,
      pageMembers: pageMembers ?? this.pageMembers,
      latestPosts: latestPosts ?? this.latestPosts,
      recentPosts: recentPosts ?? this.recentPosts,
      isLoading: isLoading ?? this.isLoading,
      createdPage: createdPage ?? this.createdPage,
      followedPage: followedPage ?? this.followedPage,
      hasMoreCreatedPages: hasMoreCreatedPages ?? this.hasMoreCreatedPages,
      hasMoreFollowedPages: hasMoreFollowedPages ?? this.hasMoreFollowedPages,
      totalCreatedPages: totalCreatedPages ?? this.totalCreatedPages,
      totalJoinedPages: totalJoinedPages ?? this.totalJoinedPages,
      error: error,
    );
  }
}