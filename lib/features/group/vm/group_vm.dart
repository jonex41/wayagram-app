import 'dart:io';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/components/modals/error.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/event/data/model/event_response_model.dart';
import 'package:wayagram/features/group/data/model/all_group_member_model.dart';
import 'package:wayagram/features/group/data/model/get_all_groups.dart';
import 'package:wayagram/features/group/data/model/group_category_model.dart';
import 'package:wayagram/features/group/data/model/group_invitation_model.dart';
import 'package:wayagram/features/group/data/model/group_popular_post_model.dart';
import 'package:wayagram/features/group/data/model/join_request_model.dart';
import 'package:wayagram/features/group/data/model/media_model.dart';
import 'package:wayagram/features/group/data/model/recommended_group_model.dart';
import 'package:wayagram/features/group/state/group_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/features/post/model/get_all_post.dart';
import 'package:wayagram/shared/cache/group.dart';
import 'package:wayagram/shared/cache/post.dart';
import 'package:wayagram/shared/features/file/repo/waya_file_repository.dart';
import 'package:wayagram/shared/features/group/notifier/group_notifier.dart';
import 'package:wayagram/shared/features/profile/model/groups.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';
import 'package:wayagram/shared/model/media_upload_model.dart';

import '../data/repo/group_repository.dart';

part 'group_vm.g.dart';

class UploadedImage {
  final String url;
  final String file;
  final String fileName;

  UploadedImage({
    required this.url,
    required this.file,
    required this.fileName,
  });
}

@riverpod
class GroupVm extends _$GroupVm {
  late final GroupRepository _groupRepository;

  @override
  GroupState build() {
    _groupRepository = ref.read(groupRepositoryProvider);
    return GroupState();
  }

  void setGroup(List<GetAllGroupDocs>? docs) {
    if ((docs?.length ?? 0) != 1) {
      return;
    }
    final groupDoc = docs!.first;
    state = state.copyWith(
      name: groupDoc.name,
      desc: groupDoc.description,
      profileImage: groupDoc.profileImage,
      coverImage: groupDoc.coverImage,
    );
  }

  void setAddedUser(String? id) {
    if (state.foundUserId == id) return;
    state = state.copyWith(foundUserId: id);
  }

  void selectRoleType(String value) {
    state = state.copyWith(roleType: value.toLowerCase());
  }

  void updateOpenToEveryone(bool value) {
    state = state.copyWith(openToEveryone: value);
  }

  void updateApproveJoinRequest(bool value) {
    state = state.copyWith(approveJoinRequest: value);
  }

  void updateOpenCommentToEveryone(bool value) {
    state = state.copyWith(comment: value);
  }

  void toggleMute(bool value) {
    state = state.copyWith(muteAndUnMute: value);
  }

  void updateRequireApproval(bool value) {
    state = state.copyWith(requireApproval: value);
  }

  void selectCategory(Select value) {
    state = state.copyWith(category: value.value);
  }

  Future<void> fetchCategory() async {
    try {
      final response = await _groupRepository.getUserCategory();

      if (response.success) {
        GroupCategoryModel responseModel = GroupCategoryModel.fromJson(
          response.data,
        );

        final List<Select>? categories = responseModel.data?.map((val) {
          return Select(
            label: '${val.name?.capitalizeFirst}',
            value: '${val.name}',
          );
        }).toList();
        state = state.copyWith(categories: categories);
      }
    } catch (_) {}
  }

  Future<bool> removeGroupMember(String groupId, String memberId) async {
    try {
      final response = await _groupRepository.removeTeamMember(
        groupId,
        memberId,
      );

      //? This is fine.
      if (response.success) {
        final groupMembers = state.allGroupMemberDocs ?? [];
        final found = groupMembers.indexWhere(
          (member) => member.userId == memberId,
        );

        //? If this was found, remove it and update.
        if (!found.isNegative) {
          groupMembers.removeAt(found);
          state = state.copyWith(allGroupMemberDocs: groupMembers);
        }
        WayaSnackBar.showToast("Member removed successfully");
        getGroupMembers(groupId);
      } else {
        if (WayaNav.context.mounted) {
          WayaUtils.showModalSheet(
            WayaNav.context,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }

      return response.success;
    } catch (_) {}

    //? Return false.
    return false;
  }

  Future<bool> createGroupPost(
    BuildContext ctx,
    String content,
    String postType,
    List<XFile> images,
    String groupId,
  ) async {
    List<UploadedImage> urls = [];
    List<String> publicUrl = [];
    // get url
    for (XFile image in images) {
      final uploadImageResponse = await _groupRepository.getUploadImage(
        image.name,
      );

      MediaUploadModel mediaUploadModel = MediaUploadModel.fromJson(
        uploadImageResponse.data,
      );
      urls.add(
        UploadedImage(
          url: mediaUploadModel.data!.url!,
          file: image.path,
          fileName: image.name,
        ),
      );
      publicUrl.add(mediaUploadModel.data!.publicUrl!);
    }
    for (UploadedImage url in urls) {
      final file = File(url.file);
      final putImageResponse = await _groupRepository.putImage(url.url, file);

      //? This is fine.
      if (!putImageResponse.success) {
        if (!ctx.mounted) return false;
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Failed to create post'),
            backgroundColor: WayaColors.error,
            duration: Duration(seconds: 2),
          ),
        );
        break;
      }
    }
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.createGroupPost(
        content,
        publicUrl,
        postType,
        groupId,
      );
      state = state.copyWith(isLoading: false, allPostData: null);

      if (response.success && ctx.mounted) {
        final group = await myGroupNotifier.getSingleGroup(groupId);
        final notifier = ref.read(pageVmProvider.notifier);
        final post = PostModel.fromJson(
          response.data['data'],
        ).copyWith(group: group);
        final previous = state.getAllPost;
        wayaPostCache.cache(post.id, post);

        state = state.copyWith(getAllPost: [post, ...(previous ?? [])]);
        if (!ctx.mounted) return false;
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text('Post created successfully!'),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
            action: SnackBarAction(
              label: "Undo",
              onPressed: () async => await notifier.deletePost(
                ctx,
                postId: post.id,
                userId: ConversationState.self.id,
                notify: false,
              ),
            ),
          ),
        );
      } else {
        if (ctx.mounted) {
          // Use a post-frame callback to ensure the UI is ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (ctx.mounted) {
              WayaUtils.showModalSheet(
                ctx,
                child: WayaErrorDialog(title: response.responseCodeError ?? ''),
              );
            }
          });
        }
      }
      return response.success;
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> editGroup(
    BuildContext ctx,
    String groupName,
    String groupDesc,
    bool groupType,
    String coverImage,
    String profileImage,
    String groupId,
    bool isOpen,
  ) async {
    final coverImageUrl = coverImage.startsWith("http")
        ? coverImage
        : await WayaFileRepository.instance.uploadFile(File(coverImage));
    final profileImageUrl = profileImage.startsWith("http")
        ? profileImage
        : await WayaFileRepository.instance.uploadFile(File(profileImage));

    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.editGroup(
        groupName,
        groupDesc,
        groupType,
        coverImageUrl ?? '',
        profileImageUrl ?? '',
        groupId,
        isOpen,
      );
      state = state.copyWith(isLoading: false);
      //? If this is fine...
      if (response.success) {
        await getSingleGroup(groupId);
        WayaNav.replaceNamed("/groups", arguments: {'index': 2});
        if (!ctx.mounted) return;
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              'Group info updated successfully!',
              style: TextStyle(
                fontFamily: WayaConstants.fontFamily,
                fontSize: 12.sp,
              ),
            ),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> muteAndUnMuteGroup(
    BuildContext ctx,
    bool mute,
    String groupId,
  ) async {
    try {
      final response = await _groupRepository.muteAndUnMuteGroup(mute, groupId);
      state = state.copyWith(isLoading: false);
      //? If this is fine...
      if (response.success && ctx.mounted) {
        myGroupNotifier.createdGroups;
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              mute
                  ? 'Group muted successfully!'
                  : 'Group unMuted successfully!',
              style: TextStyle(
                fontFamily: WayaConstants.fontFamily,
                fontSize: 12.sp,
              ),
            ),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> updateGroupSetting(
    BuildContext ctx,
    bool isOpen,
    bool approveJoinRequest,
    String groupId,
  ) async {
    try {
      final response = await _groupRepository.updateGroupSetting(
        isOpen,
        approveJoinRequest,
        groupId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              'Group setting updated successfully!',
              style: TextStyle(
                fontFamily: WayaConstants.fontFamily,
                fontSize: 12.sp,
              ),
            ),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> updateGroupGeneralSettings(
    bool isEveryOneAllowFollow,
    bool isEveryOneAllowComment,
  ) async {
    try {
      final response = await _groupRepository.updateGroupGeneralSettings(
        isEveryOneAllowFollow,
        isEveryOneAllowComment,
      );

      //? If this is fine.
      if (response.success) {
        return true;
      }

      return response.success;
    } catch (_) {}
    return false;
  }

  Future<(bool, bool)> getGroupGeneralSettings() async {
    try {
      // API call

      final response = await _groupRepository.getGroupGeneralSettings();

      if (response.success) {
        return (
          response.data["data"]["allowJoin"] == true,
          response.data["data"]["approveJoinRequest"] == true,
        );
      }
      return (false, false);
    } catch (_) {
    } finally {}
    return (false, false);
  }

  // void prefillFunc(GroupModel group) {
  //   state = state.copyWith(
  //     groupName: TextEditingController(text: group.name),
  //     groupDescription: TextEditingController(text: group.description),
  //   );
  // }

  Future<void> approveRequest(
    BuildContext ctx,
    String requestId,
    String groupId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.approveJoinRequest(requestId);
      state = state.copyWith(isLoading: false);
      if (response.success && ctx.mounted) {
        getJoinRequest(groupId);
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Request approved successfully!'),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> removeTeamMember(
    BuildContext ctx,
    String memberId,
    String groupId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.removeTeamMember(
        groupId,
        memberId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success) {
        await getGroupMembers(groupId);
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Member removed successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> rejectRequest(
    BuildContext ctx,
    String requestId,
    String groupId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.rejectJoinRequest(requestId);
      state = state.copyWith(isLoading: false);
      if (response.success) {
        getJoinRequest(groupId);
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Request declined successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> acceptGroupInvitation(
    BuildContext ctx,
    String invitationId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.acceptGroupInvitation(
        invitationId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success && ctx.mounted) {
        getGroupInvitation();
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Invitation accepted successfully!'),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> rejectGroupInvitation(
    BuildContext ctx,
    String invitationId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.rejectGroupInvitation(
        invitationId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success && ctx.mounted) {
        getGroupInvitation();
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Invitation declined successfully!'),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> inviteUserToGroup(
    BuildContext ctx,
    String groupId,
    String role,
    String targetId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.inviteUserToGroup(
        groupId,
        role,
        targetId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success) {
        getGroupMembers(groupId);
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
        WayaNav.goBack();
      }

      return response.success;
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }

    return false;
  }

  Future<bool> updateTeamMember(
    BuildContext ctx,
    String role,
    String groupId,
    String memberId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.updateTeamMember(
        role,
        groupId,
        memberId,
      );
      state = state.copyWith(isLoading: false);
      if (response.success) {
        getGroupMembers(groupId);
      } else {
        if (ctx.mounted) {
          WayaUtils.showModalSheet(
            ctx,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
        WayaNav.goBack();
      }

      return response.success;
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }

    return false;
  }

  Future<void> getGroupMedia(String groupId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getGroupMedia(groupId);
      state = state.copyWith(isLoading: false);
      if (response.success) {
        MediaModel responseModel = MediaModel.fromJson(response.data);

        state = state.copyWith(
          mediaModelDocs: responseModel.data?.docs?.where((model) {
            var length = model.media?.length ?? 0;
            return length > 0;
          }).toList(),
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getGroupInvitation() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getGroupInvitation();
      state = state.copyWith(isLoading: false);
      if (response.success) {
        GroupInvitationModel responseModel = GroupInvitationModel.fromJson(
          response.data,
        );
        state = state.copyWith(
          groupInvitationModelDocs: responseModel.data?.docs,
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getGroupSinglePosts(String groupId) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.fetchSingleGroupPost(
        groupId,
        state.allPostData?.data?.nextPage ?? 1,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        final result = <PostModel>[];

        //? First, these ones.
        GetAllPost responseModel = GetAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        //? If the current post data is not the current page.
        if ((state.allPostData?.data?.page ?? 1) > 1) {
          result.addAll(state.getAllPost ?? []);
        }

        //? Now, add all the newer posts.
        result.addAll(responseModel.data?.docs ?? []);

        //? Now, move forward.
        state = state.copyWith(
          getAllPost: result,
        mediaAllPost:   responseModel.data?.docs?.where((model) {
            var length = model.media?.length ?? 0;
            return length > 0;
          }).toList(),
          postCount: responseModel.data?.totalDocs,
          allPostData: responseModel,
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getGroupPosts(String groupId) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getGroupPost(
        groupId,
        state.allPostData?.data?.nextPage ?? 1,
      );
      state = state.copyWith(isLoading: false);
      if (response.success) {
        final result = <PostModel>[];

        //? First, these ones.
        GetAllPost responseModel = GetAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        //? If the current post data is not the current page.
        if ((state.allPostData?.data?.page ?? 1) > 1) {
          result.addAll(state.getAllPost ?? []);
        }

        //? Now, add all the newer posts.
        result.addAll(responseModel.data?.docs ?? []);

        //? Now, move forward.
        state = state.copyWith(
          getAllPost: result,
          postCount: responseModel.data?.totalDocs,
          allPostData: responseModel,
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<List<GroupModel>?> getSingleGroup(String id) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getSingleGroup(id);
      state = state.copyWith(isLoading: false);
      if (response.success) {
        GetAllGroups responseModel = GetAllGroups.fromJson(response.data);
        wayaGroupCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(getAllGroups: responseModel.data?.docs);
        return responseModel.data?.docs;
      }
    } catch (_) {
    } finally {}
    return null;
  }

  Future<List<GroupModel>?> getAllGroups() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getAllGroups();
      state = state.copyWith(isLoading: false);
      if (response.success) {
        GetAllGroups responseModel = GetAllGroups.fromJson(response.data);
        wayaGroupCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(getAllGroups: responseModel.data?.docs);
        return responseModel.data?.docs;
      }
    } catch (_) {
    } finally {}
    return null;
  }

  Future<void> getGroupMembers(String groupId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getGroupMember(groupId);
      state = state.copyWith(isLoading: false);
      bool isAdmin = false;
      if (response.success) {
        AllGroupMemberModel responseModel = AllGroupMemberModel.fromJson(
          response.data,
        );
        for (var model in responseModel.data?.docs ?? <AllGroupMemberDocs>[]) {
          if (ConversationState.self.id == model.userId &&
              model.role?.toLowerCase() == 'admin') {
            isAdmin = true;
          }
        }
        state = state.copyWith(
          allGroupMemberDocs: responseModel.data?.docs,
          isAdmin: isAdmin,
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getPopularPosts() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.fetchPopularPost();
      state = state.copyWith(isLoading: false);

      if (response.success) {
        GroupPopularPostModel responseModel = GroupPopularPostModel.fromJson(
          response.data,
        );
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        state = state.copyWith(groupPopularPostdocs: responseModel.data?.docs);
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getRecommendedGroups({
    int? page = 1,
    int? limit = 40,
    bool? hasNextPage,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.recommendedGroup();
      state = state.copyWith(isLoading: false);
      if (response.success) {
        RecommendedGroupModel responseModel = RecommendedGroupModel.fromJson(
          response.data,
        );
        wayaGroupCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(
          isLoading: false,
          recommendedGroupDocs: responseModel.data?.docs,
          hasNextPage: responseModel.data?.hasNextPage,
        );
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getEvent() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.getEvent();
      state = state.copyWith(isLoading: false);
      if (response.success) {
        EventResponse responseModel = EventResponse.fromJson(response.data);
        state = state.copyWith(fetchAllEventDocs: responseModel.data.docs);
      }
    } catch (_) {
    } finally {}
  }

  Future<void> getJoinRequest(String groupId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _groupRepository.joinRequest(groupId);
      state = state.copyWith(isLoading: false);
      if (response.success) {
        JoinRequestModel responseModel = JoinRequestModel.fromJson(
          response.data,
        );
        state = state.copyWith(joinRequestDocs: responseModel.data?.docs);
      } else {
        if (WayaNav.context.mounted) {
          WayaUtils.showModalSheet(
            WayaNav.context,
            child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          );
        }
      }
    } catch (_) {}
  }

  Future<bool> reportGroup({
    required String groupId,
    required String reason,
    String? comment,
  }) async {
    try {
      state = state.copyWith(isReportingGroup: true);
      final response = await _groupRepository.reportGroup(groupId, reason);
      return response.success;
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(isReportingGroup: false);
    }
  }

  Future<bool> updateGroupViewCount(String groupId) async {
    final response = await _groupRepository.updateGroupViewCount(groupId);
    return response.success;
  }
}

@riverpod
GroupRepository groupRepository(Ref ref) {
  return GroupRepository.instance;
}
