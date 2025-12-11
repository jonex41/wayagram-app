import 'package:wayagram/core/service/api_service/api_service.dart';
import 'package:wayagram/core/service/repos/base_repository.dart';
import 'package:wayagram/core/utils/utils.dart';

class PageRepository extends BaseRepository {
  static const serviceUrl = WayaServiceUri.graph;
  static final instance = PageRepository._();
  PageRepository._();

  factory PageRepository() => instance;

  Future<WayaRequestResponse> createPost(
    String content,
    List<String> images,
    postType, [
    String? originalPostId,
  ]) {
    final payload = {
      "content": content,
      "type": "generic",
      "media": images,
      "privacy": postType,
    };

    return post("$serviceUrl/posts", payload);
  }

  Future<WayaRequestResponse> createPagePost(
    String content,
    List<String> images,
    String postType,
    String pageId,
  ) {
    final payload = {
      "content": content,
      "pageId": pageId,
      "type": "generic",
      "media": images,
      "privacy": postType,
    };

    return post("$serviceUrl/posts", payload);
  }

  Future<WayaRequestResponse> getUploadImage(String image) {
    return get("$serviceUrl/signed-url/$image");
  }

  Future<WayaRequestResponse> fetchSinglePagePost(
    String pageId, [
    int page = 1,
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/posts?pageId=$pageId&status=active&page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> putImage(String url, image) {
    return put(
      url,
      image,
      contentType: 'image/jpeg',
      isBinary: true,
      isWgUrl: false,
      isAuth: false,
    );
  }

  Future<WayaRequestResponse> bookMarkPost(String postId) {
    final payload = {};
    return post("$serviceUrl/posts/bookmarks/$postId", payload);
  }

  Future<WayaRequestResponse> removeBookMark(String bookmarkId) {
    final payload = {};
    return post("$serviceUrl/posts/bookmarks/$bookmarkId", payload);
  }

  Future<WayaRequestResponse> sharePost(String postId) {
    final payload = {"shareType": "external"};
    return post("$serviceUrl/posts/share/$postId", payload);
  }

  Future<WayaRequestResponse> likePost(String postId) {
    final payload = {};
    return post("$serviceUrl/posts/likes/$postId", payload);
  }

  Future<WayaRequestResponse> unlikePost(String postId) {
    return delete("$serviceUrl/posts/likes/$postId");
  }

  Future<WayaRequestResponse> repost(String postId) {
    final payload = {};
    return post("$serviceUrl/posts/repost/$postId", payload);
  }

  Future<WayaRequestResponse> repostWithComment(String postId, String comment) {
    final payload = {"content": comment};
    return post("$serviceUrl/posts/repost/$postId", payload);
  }

  Future<WayaRequestResponse> editRepostWithComment(
    String postId,
    String comment,
  ) {
    final payload = {"content": comment};
    return patch("$serviceUrl/posts/repost/$postId", payload);
  }

  Future<WayaRequestResponse> savePost(String postId) {
    return delete("$serviceUrl/posts/$postId/archive");
  }

  Future<WayaRequestResponse> deletePost(String postId) {
    return delete("$serviceUrl/posts/$postId");
  }

  Future<WayaRequestResponse> fetchPost(String userId) {
    return get("$serviceUrl/posts?userId=$userId&status=active");
  }

  Future<WayaRequestResponse> fetchSinglePost(String postId) {
    return get("$serviceUrl/posts?id=$postId");
  }

  Future<WayaRequestResponse> fetchAPost(String postId) {
    return get("$serviceUrl/posts/$postId");
  }

  Future<WayaRequestResponse> commentOnPost(
    String postId,
    String content,
    String? parentCommentId,
  ) {
    final payload = {
      "content": content,
      if (parentCommentId != null) "parentCommentId": parentCommentId,
    };
    return post("$serviceUrl/posts/comments/$postId", payload);
  }

  Future<WayaRequestResponse> reportPage(String pageId, String reason) {
    final payload = {"pageId": pageId, "reason": reason};
    return post("$serviceUrl/reports/create", payload);
  }

  Future<WayaRequestResponse> reportPost(
    String postId,
    String reason,
    String? comment,
  ) {
    final payload = {"postId": postId, "reason": reason, "comment": comment};
    // return post("$serviceUrl/posts/report", payload, showErrors: true);
    return post("$serviceUrl/reports/create", payload);
  }

  // Future<WayaRequestResponse> likePost(postId) {
  //   return post("$serviceUrl/posts/$postId/likes");
  // }

  Future<WayaRequestResponse> removeRepost(String id) async {
    return delete("$serviceUrl/posts/$id/comment");
  }

  Future<WayaRequestResponse> editPost(
    String content,
    List<String> images,
    postType,
    String postId,
  ) {
    print(
      "meeeen ${{"content": content, "media": images, "privacy": postType}.toString()}",
    );
    final payload = {"content": content, "media": images, "privacy": postType};
    print("url ${"$serviceUrl/posts/$postId"}");

    return patch("$serviceUrl/posts/$postId", payload);
  }

  Future<WayaRequestResponse> reactOnPost(String postId, type) async {
    return post("$serviceUrl/posts/$postId/like", postId);
  }

  Future<WayaRequestResponse> removeReaction(
    String postId,
    String? reactionId,
  ) async {
    return delete("$serviceUrl/posts/$postId/like");
    // return getBooleanResponse(response);
  }

  Future<WayaRequestResponse> getComments(
    String postId, [
    String? parentId,
    int page = 1,
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/posts/comments/$postId?${parentId != null ? 'parentCommentId=$parentId&' : ''}page=$page&limit=$limit",
    );
  }

  Future<WayaRequestResponse> getSingleComment(
    String postId,
    String commentId,
  ) {
    return get("$serviceUrl/posts/comments/$postId?id=$commentId");
  }

  Future<WayaRequestResponse> deleteComment(String commentId) async {
    return delete("$serviceUrl/posts/comments/$commentId");
  }

  Future<WayaRequestResponse> likeComment(String commentId) async {
    return post("$serviceUrl/posts/comments/likes/$commentId", {});
  }

  Future<WayaRequestResponse> unlikeComment(String commentId) async {
    return delete("$serviceUrl/posts/comments/likes/$commentId");
  }

  Future<WayaRequestResponse> editComment(
    String commentId,
    String content,
  ) async {
    return patch("$serviceUrl/posts/comments/$commentId", {"content": content});
  }

  Future<WayaRequestResponse> getFollowing() {
    return get("$serviceUrl/follow/following");
  }

  Future<WayaRequestResponse> getFollowers(String pageId) {
    return get("$serviceUrl/pages/followers/$pageId");
  }

  Future<WayaRequestResponse> createPage(
    String pageName,
    String pageDesc,
    bool pageType,
    String coverImage,
    String profileImage,
    String category,
  ) {
    final payload = {
      "name": pageName,
      "description": pageDesc,
      "isPublic":
          pageType, //Optional field, if you leave it blank it defaults to false
      "coverImage": coverImage,
      // "isOpen": isOpen,
      "profileImage": profileImage,
      "categories": [category],
    };

    return post("$serviceUrl/pages", payload);
  }

  Future<WayaRequestResponse> getPageMedia(
    String pageId, [
    int page = 1,
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/posts/posts/media?status=active&orderBy=popularityScore&orderDirection=DESC&privacy=public&pageId=$pageId",
    );
  }

  Future<WayaRequestResponse> getUserCategory() {
    return get("$serviceUrl/interests/categories");
  }

  Future<WayaRequestResponse> getAllPosts({int? limit = 200}) async {
    return get(
      "$serviceUrl/posts/?status=active&orderBy=popularityScore&orderDirection=DESC&privacy=public&limit=$limit",
    );
  }

  Future<WayaRequestResponse> fetchPopularPost() {
    return get("$serviceUrl/pages/popular-posts");
  }

  Future<WayaRequestResponse> getAllPostsWithCategory({
    required String category,
    required int page,
    int? limit = 5,
  }) async {
    return get(
      "$serviceUrl/posts/?status=active&orderBy=popularityScore&orderDirection=DESC&privacy=public&categories=$category&page=$page&limit=$limit",
    );
  }

  Future<WayaRequestResponse> getAllPages(
    String ownerId, [
    int page = 1,
    int limit = 500,
  ]) {
    return get(
      "$serviceUrl/pages?page=$page&limit=$limit&ownerId=$ownerId&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getAllManagedPages([
    int page = 1,
    int limit = 500,
  ]) {
    return get(
      "$serviceUrl/pages/my-managed-pages?limit=$limit&page=1&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getAllPagesSearch([
    int page = 1,
    int limit = 500,
  ]) {
    return get(
      "$serviceUrl/pages?page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getSinglePage(String pageId) {
    return get("$serviceUrl/pages?id=$pageId");
  }

  Future<WayaRequestResponse> deletePage(String pageId) async {
    return delete("$serviceUrl/pages/$pageId");
  }

  Future<WayaRequestResponse> getPageMembers(String pageId) {
    return get("$serviceUrl/pages/team-members/$pageId");
  }

  Future<WayaRequestResponse> getPageInvitation() {
    return get("$serviceUrl/pages/user/invitations");
  }

  Future<WayaRequestResponse> acceptPageInvitation(String invitationId) {
    final payload = {};

    return post("$serviceUrl/pages/invitations/$invitationId/accept", payload);
  }

  Future<WayaRequestResponse> rejectPageInvitation(String invitationId) {
    final payload = {};

    return post("$serviceUrl/pages/invitations/$invitationId/reject", payload);
  }

  Future<WayaRequestResponse> inviteUserToPage(
    String role,
    String pageId,
    String memberId,
  ) {
    final payload = {"role": role};

    print("home $serviceUrl/pages/$pageId/team-members/$memberId");

    return post("$serviceUrl/pages/$pageId/team-members/$memberId", payload);
  }

  Future<WayaRequestResponse> updateTeamMember(
    String role,
    String pageId,
    String memberId,
  ) {
    final payload = {"role": role};

    return put("$serviceUrl/pages/$pageId/team-members/$memberId", payload);
  }

  Future<WayaRequestResponse> editPage(
    String name,
    String desc,
    bool pageType,
    String coverImage,
    String profileImage,
    String pageId,
  ) {
    final payload = {
      "name": name,
      "description": desc,
      "isPublic": pageType,
      "coverImage": coverImage,
      "profileImage": profileImage,
    };

    return put("$serviceUrl/pages/$pageId", payload);
  }

  Future<WayaRequestResponse> removePageTeamMember(
    String pageId,
    String memberId,
  ) async {
    return delete("$serviceUrl/pages/$pageId/team-members/$memberId");
  }

  Future<WayaRequestResponse> followPage(String pageId) async {
    final payload = {};
    return post("$serviceUrl/pages/follow/$pageId", payload);
  }

  Future<WayaRequestResponse> unFollowPage(String pageId) async {
    return delete("$serviceUrl/pages/follow/$pageId");
  }

  Future<WayaRequestResponse> getPagesAUserFollows([
    int page = 1,
    int limit = 15,
  ]) {
    return get("$serviceUrl/pages/user/followings?page=$page&limit=$limit");
  }

  Future<WayaRequestResponse> getRecommendedPages([
    int page = 1,
    int limit = 1500,
  ]) {
    return get("$serviceUrl/pages/recommended?page=$page&limit=$limit");
  }

  Future<WayaRequestResponse> updatePageSetting(
    bool isOpen,
    bool everyoneCanComment,
    bool adminsCanCreate,
    pageId,
  ) {
    final payload = {
      "isOpen": isOpen,
      "everyoneCanComment": everyoneCanComment,
      "adminsCanCreate": adminsCanCreate,
    };

    return patch("$serviceUrl/pages/update-setting/$pageId", payload);
  }

  //Post general settings
  Future<WayaRequestResponse> getPostSettings() {
    return get("$serviceUrl/post-settings/");
  }

  Future<WayaRequestResponse> updatePostSettings(
    bool oldPostPrivacy,
    bool newPostPrivacy,
    bool whoCanComment,
  ) async {
    return patch("$serviceUrl/post-settings/update", {
      "oldPostprivacy": oldPostPrivacy ? "public" : "private",
      "newPostprivacy": newPostPrivacy ? "public" : "private",
      "whoCanComment": whoCanComment ? "public" : "private",
    });
  }

  //Page general settings
  Future<WayaRequestResponse> updatePageGeneralSettings(
    bool isEveryOneAllowFollow,
    bool isEveryOneAllowComment,
  ) async {
    return patch("$serviceUrl/user/page-settings", {
      "allowFollow": isEveryOneAllowFollow,
      "allowComments": isEveryOneAllowComment,
    });
  }

  Future<WayaRequestResponse> getPageGeneralSettings() {
    return get("$serviceUrl/user/page-settings");
  }

  Future<WayaRequestResponse> updatePageViewCount(String pageId) {
    return post('$serviceUrl/client/pages/view/$pageId', {});
  }

  Future<WayaRequestResponse> joinRequest(String groupId) {
    print("$serviceUrl/pages/$groupId/join-requests");
    return get("$serviceUrl/pages/$groupId/join-requests");
  }

  Future<WayaRequestResponse> approveJoinRequest(
    String pageId,
    String followerId,
  ) {
    print("$serviceUrl/pages/$pageId/join-requests/$followerId/approve");
    return post(
      "$serviceUrl/pages/$pageId/join-requests/$followerId/approve",
      {},
    );
  }

  Future<WayaRequestResponse> rejectJoinRequest(
    String pageId,
    String followerId,
  ) {
    return post(
      "$serviceUrl/pages/$pageId/join-requests/$followerId/reject",
      {},
    );
  }
}
