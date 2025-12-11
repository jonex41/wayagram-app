import 'package:wayagram/core/service/api_service/request_model.dart';
import 'package:wayagram/core/service/repos/base_repository.dart';
import 'package:wayagram/core/utils/utils.dart';

class GroupRepository extends BaseRepository {
  static const serviceUrl = WayaServiceUri.graph;
  static final instance = GroupRepository._();

  factory GroupRepository() => instance;
  GroupRepository._();

  Future<WayaRequestResponse> createGroup(
    String groupName,
    String groupDesc,
    bool groupType,
    String coverImage,
    String profileImage,
    String category,
    bool isOpen,
  ) {
    final payload = {
      "name": groupName,
      "description": groupDesc,
      "isPrivate":
          groupType, //Optional field, if you leave it blank it defaults to false
      //"isOpen": isOpen, // this defaults to true if it is not inserted
      "coverImage": coverImage,
      "profileImage": profileImage,
      "categories": [category],
    };

    return post("$serviceUrl/groups", payload);
  }

  Future<WayaRequestResponse> getUploadImage(String image) {
    return get("$serviceUrl/signed-url/$image");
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

  Future<WayaRequestResponse> createGroupPost(
    String content,
    List<String> images,
    String postType,
    String groupId,
  ) {
    final payload = {
      "content": content,
      "groupId": groupId,
      "type": "generic",
      "media": images,
      "privacy": postType,
    };

    return post("$serviceUrl/posts", payload);
  }

  Future<WayaRequestResponse> muteAndUnMuteGroup(bool mute, String groupId) {
    final payload = {"mute": mute};
    return patch("$serviceUrl/groups/mute/$groupId", payload);
  }

  Future<WayaRequestResponse> getUserCategory() {
    return get("$serviceUrl/interests/categories");
  }

  Future<WayaRequestResponse> editGroup(
    String groupName,
    String groupDesc,
    bool groupType,
    String coverImage,
    String profileImage,
    groupId,
    bool isOpen,
  ) {
    final payload = {
      "name": groupName,
      "description": groupDesc,
      "isPrivate":
          groupType, //Optional field, if you leave it blank it defaults to false
      //"isOpen": isOpen, // this defaults to true if it is not inserted
      "coverImage": coverImage,
      "profileImage": profileImage,
    };

    return put("$serviceUrl/groups/$groupId", payload);
  }

  Future<WayaRequestResponse> getGroupsForUser(
    String userId,
    int page,
    int limit,
  ) async {
    return httpClient.getHttp(
      "$serviceUrl/groups?ownerId=$userId&page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> leaveGroup(String groupId) {
    final payload = {};
    return post("$serviceUrl/groups/leave/$groupId", payload);
  }

  Future<WayaRequestResponse> joinGroup(String groupId) {
    final payload = {};
    return post("$serviceUrl/groups/join/$groupId", payload);
  }

  Future<WayaRequestResponse> deleteGroup(String groupId) {
    return delete("$serviceUrl/groups/$groupId");
  }

  Future<WayaRequestResponse> removeTeamMember(String groupId, memberId) {
    return delete("$serviceUrl/groups/$groupId/members/$memberId");
  }

  Future<WayaRequestResponse> getSingleGroup(String id) {
    return get("$serviceUrl/groups?id=$id");
  }

  Future<WayaRequestResponse> fetchSingleGroupPost(
    String groupId, [
    int page = 1,
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/posts?groupId=$groupId&page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getMyGroups([int page = 1, int limit = 150]) {
    return get(
      "$serviceUrl/groups/user-groups?page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getAllGroups([int page = 1, int limit = 500]) {
    return get(
      "$serviceUrl/groups?page=$page&limit=$limit&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getGroupPost(
    String groupId, [
    int page = 1,
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/groups/popular-post?groupId=$groupId&page=$page&limit=$limit",
    );
  }

  Future<WayaRequestResponse> getGroupMember(String groupId) {
    return get("$serviceUrl/groups/members?groupId=$groupId");
  }

  Future<WayaRequestResponse> fetchPopularPost() {
    return get("$serviceUrl/groups/popular-post");
  }

  Future<WayaRequestResponse> getEvent() {
    return get("$serviceUrl/events/get-event");
  }

  Future<WayaRequestResponse> joinRequest(String groupId) {
    return get("$serviceUrl/groups/join-requests/$groupId?rstatus=pending");
  }

  Future<WayaRequestResponse> getJoinedGroup([int page = 1, int limit = 15]) {
    return get(
      "$serviceUrl/groups/joined-groups?page=$page&orderBy=createdAt&orderDirection=DESC&limit=$limit",
    );
  }

  Future<WayaRequestResponse> getGroupMedia(
    String groupId, [
    int page = 1,
    int limit = 15,
  ]) {
    print(
      "$serviceUrl/posts/posts/media?status=active&orderBy=popularityScore&orderDirection=DESC&privacy=public&groupId=$groupId",
    );
    return get(
      "$serviceUrl/posts/posts/media?status=active&orderBy=popularityScore&orderDirection=DESC&privacy=public&groupId=$groupId",
    );
  }

  Future<WayaRequestResponse> reportGroup(String groupId, String reason) {
    final payload = {"groupId": groupId, "reason": reason};
    return post("$serviceUrl/reports/create", payload);
  }

  Future<WayaRequestResponse> approveJoinRequest(String requestId) {
    final payload = {"targetUserId": "", "role": "member"};
    return post("$serviceUrl/groups/join-requests/approve/$requestId", payload);
  }

  Future<WayaRequestResponse> acceptGroupInvitation(String invitationId) {
    final payload = {};
    return post("$serviceUrl/groups/invitations/accept/$invitationId", payload);
  }

  Future<WayaRequestResponse> updateTeamMember(
    String role,
    String groupId,
    String memberId,
  ) {
    final payload = {"role": role};

    return put("$serviceUrl/groups/$groupId/members/$memberId", payload);
  }

  Future<WayaRequestResponse> rejectJoinRequest(String requestId) {
    final payload = {};
    return post("$serviceUrl/groups/join-requests/reject/$requestId", payload);
  }

  Future<WayaRequestResponse> rejectGroupInvitation(String invitationId) {
    final payload = {};
    return post("$serviceUrl/groups/invitations/reject/$invitationId", payload);
  }

  Future<WayaRequestResponse> getGroupInvitation() {
    return get("$serviceUrl/groups/invitations");
  }

  Future<WayaRequestResponse> inviteUserToGroup(
    String groupId,
    String role,
    targetId,
  ) {
    final payload = {"targetUserId": targetId, "role": role};
    return post("$serviceUrl/groups/invitations/$groupId", payload);
  }

  // recommended groups
  Future<WayaRequestResponse> recommendedGroup({
    int? page = 1,
    int? limit = 40,
  }) {
    return get("$serviceUrl/groups/recommended?page=$page&limit=$limit");
  }

  Future<WayaRequestResponse> followUser(String followingId) {
    final payload = {};
    return post("$serviceUrl/follow/$followingId", payload);
  }

  Future<WayaRequestResponse> commentOnPost(String postId, content) {
    final payload = {
      "content": content,
      //"parentCommentId": postId // this is optional and is only required for child comment.
    };
    return post("$serviceUrl/posts/comments/$postId", payload);
  }

  Future<WayaRequestResponse> reactOnPost(String postId, type) async {
    return post("$serviceUrl/posts/$postId/like", postId);
  }

  Future<WayaRequestResponse> removeReaction(
    String postId,
    String? reactionId,
  ) async {
    return delete("$serviceUrl/posts/$postId/like");
  }

  Future<WayaRequestResponse> getComment(String postId) {
    return get("$serviceUrl/posts/comments/$postId");
  }

  Future<WayaRequestResponse> deleteComment(String commentId) async {
    return delete("$serviceUrl/posts/$commentId/comment");
  }

  Future<WayaRequestResponse> updateGroupSetting(
    bool isOpen,
    bool approveJoinRequest,
    groupId,
  ) {
    final payload = {
      "approveJoinRequest": approveJoinRequest,
      "isOpen": isOpen,
    };
    return patch("$serviceUrl/groups/update-setting/$groupId", payload);
  }

  Future<WayaRequestResponse> checkJoinGroupRequest(String groupId) {
    return get("$serviceUrl/groups/check-join/$groupId");
  }

  // Group general settings
  Future<WayaRequestResponse> updateGroupGeneralSettings(
    bool allowJoin,
    bool approveJoinRequest,
  ) async {
    return patch("$serviceUrl/user/group-settings", {
      "allowJoin": allowJoin,
      "approveJoinRequest": approveJoinRequest,
    });
  }

  Future<WayaRequestResponse> getGroupGeneralSettings() {
    return get("$serviceUrl/user/group-settings");
  }

  Future<WayaRequestResponse> updateGroupViewCount(String groupId) {
    return post('$serviceUrl/client/groups/view/$groupId', {});
  }
}
