import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/components/modals/error.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/group/data/model/group_category_model.dart';
import 'package:wayagram/features/group/data/model/join_request_model.dart';
import 'package:wayagram/features/group/data/model/page_base_request_model.dart';
import 'package:wayagram/features/pages/data/model/get_page_member_model.dart';
import 'package:wayagram/features/pages/data/model/page_follower_model.dart';
import 'package:wayagram/features/pages/data/model/page_invitation_model.dart';
import 'package:wayagram/features/pages/data/model/page_media_model.dart';
import 'package:wayagram/features/pages/data/model/page_popular_post_model.dart';
import 'package:wayagram/features/pages/state/page_state.dart';
import 'package:wayagram/features/pages/data/model/pages_users_follow_model.dart';
import 'package:wayagram/features/pages/data/repo/page_repository.dart';
import 'package:wayagram/features/post/model/fetch_all_post.dart';
import 'package:wayagram/features/post/model/get_all_post.dart';
import 'package:wayagram/shared/cache/page.dart';
import 'package:wayagram/shared/cache/post.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';
import 'package:wayagram/shared/model/media_upload_model.dart';
import '../../group/data/model/group_post_model.dart';

part 'pages_vm.g.dart';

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
class PageVm extends _$PageVm {
  late final PageRepository _pageRepository;

  @override
  PageState build() {
    _pageRepository = PageRepository.instance;
    return PageState();
  }

  void selectCategory(Select value) {
    state = state.copyWith(category: value.value);
  }

  void updateOpenCommentToEveryone(bool value) {
    state = state.copyWith(comment: value);
  }

  void updateOpenToEveryone(bool value) {
    state = state.copyWith(openToEveryone: value);
  }

  void updateAdminCanCreate(bool value) {
    state = state.copyWith(adminCanCreate: value);
  }

  Future<void> fetchCategory() async {
    try {
      final response = await _pageRepository.getUserCategory();

      if (response.success) {
        final responseModel = GroupCategoryModel.fromJson(response.data);
        final categories = responseModel.data?.map((val) {
          return Select(
            label: '${val.name?.capitalizeFirst}',
            value: '${val.name}',
          );
        }).toList();

        state = state.copyWith(categories: categories);
      }
    } catch (e) {
      // Error handling removed - PageState doesn't have error field
    }
  }

  Future<void> unsavePost(BuildContext context, String postId) async {
    try {
      final response = await _pageRepository.removeBookMark(postId);

      if (response.statusCode == 200) {
        await getSinglePost(postId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post unsaved successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to unsave post. Try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error unsaving post. Try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> savePost(BuildContext context, String postId) async {
    try {
      final response = await _pageRepository.savePost(postId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await getSinglePost(postId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post saved successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save post. Try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error saving post. Try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<PostModel?> getSinglePost(String postId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.fetchSinglePost(postId);

      if (response.success) {
        final responseModel = GetAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        state = state.copyWith(
          getAllPost: responseModel.data?.docs,
          isLoading: false,
        );

        return responseModel.data?.docs?.first;
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }

    return null;
  }

  Future<void> getPagePosts(String pageId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.fetchSinglePagePost(
        pageId,
        state.allPostData?.data?.nextPage ?? 1,
      );

      if (response.success) {
        final result = <PostModel>[];
        final responseModel = GetAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        if ((state.allPostData?.data?.page ?? 1) > 1) {
          result.addAll(state.getAllPost ?? []);
        }

        result.addAll(responseModel.data?.docs ?? []);

        state = state.copyWith(
          getAllPost: result,
          postCount: responseModel.data?.totalDocs,
          allPostData: responseModel,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> deletePost(
    BuildContext ctx, {
    required String postId,
    required String userId,
    bool notify = true,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.deletePost(postId);

      if (response.success) {
        wayaPostCache.deleteItem(postId);

        if (notify && ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Post deleted successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }

        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setAddedUser(String? id) {
    if (state.foundUserId == id) return;
    state = state.copyWith(foundUserId: id);
  }

  void selectRoleType(String value) {
    state = state.copyWith(roleType: value.toLowerCase());
  }

  // Additional methods from original PageVm
  Future<void> fetchSavedPosts(String userId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.fetchPost(userId);

      if (response.success) {
        final responseModel = FetchAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(
          fetchAllPostData: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getAllPosts(String id) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.fetchPost(id);

      if (response.success) {
        final responseModel = GetAllPost.fromJson(response.data);
        final postModel = GroupPostModel.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);

        state = state.copyWith(
          getAllPost: responseModel.data?.docs,
          postCount: postModel.data?.totalPages,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> reportPage({
    required String pageId,
    required String reason,
    String? comment,
  }) async {
    try {
      state = state.copyWith(isReportingPage: true);
      final response = await _pageRepository.reportPage(pageId, reason);
      state = state.copyWith(isReportingPage: false);

      return response.success;
    } catch (_) {
      return false;
    } finally {
      state = state.copyWith(isReportingPage: false);
    }
  }

  Future<void> reportPost({
    required String postId,
    required String reason,
    String? comment,
  }) async {
    try {
      state = state.copyWith(isReportingPost: true);
      final response = await _pageRepository.reportPost(
        postId,
        reason,
        comment,
      );

      if (response.success) {
        wayaPostCache.deleteItem(postId);
        WayaNav.goBack();

        if (WayaNav.context.mounted) {
          await WayaUtils.showNotice(
            context: WayaNav.context,
            title: "Thank you for reporting",
            onPress: () => WayaNav.goBack(),
            icon: Image.asset(WayaAssets.images.eCheckEvent.path, scale: 1.5),
            message:
                'Your report has been submitted. Our team will review the issue and take appropriate action.',
            buttonText: 'Go Back',
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isReportingPost: false);
    }
  }

  Future<void> reportGroupPost({
    required String postId,
    required String reason,
    String? comment,
    required BuildContext context,
  }) async {
    try {
      state = state.copyWith(isReportingPost: true);
      final response = await _pageRepository.reportPost(
        postId,
        reason,
        comment,
      );

      if (response.success) {
        wayaPostCache.deleteItem(postId);
        if (context.mounted) {
          await WayaUtils.showNotice(
            context: WayaNav.context,
            title: "Thank you for reporting",
            onPress: () => WayaNav.goBack(),
            icon: Image.asset(WayaAssets.images.eCheckEvent.path, scale: 1.5),
            message:
                'Your report has been submitted. Our team will review the issue and take appropriate action.',
            buttonText: 'Go to Page Dashboard',
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isReportingPost: false);
    }
  }

  Future<void> createPost(
    BuildContext ctx,
    String content,
    String postType,
    List<XFile> images,
  ) async {
    final urls = <UploadedImage>[];
    final publicUrl = <String>[];

    try {
      state = state.copyWith(isLoading: true);

      // Get upload URLs
      for (final image in images) {
        final uploadImageResponse = await _pageRepository.getUploadImage(
          image.name,
        );
        final mediaUploadModel = MediaUploadModel.fromJson(
          uploadImageResponse.data,
        );

        urls.add(
          UploadedImage(
            url: mediaUploadModel.data?.url ?? '',
            file: image.path,
            fileName: image.name,
          ),
        );
        publicUrl.add(mediaUploadModel.data?.publicUrl ?? '');
      }

      // Upload images
      for (final url in urls) {
        final file = File(url.file);
        final putImageResponse = await _pageRepository.putImage(url.url, file);

        if (!putImageResponse.success) {
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Failed to create post'),
                backgroundColor: WayaColors.error,
                duration: Duration(seconds: 2),
              ),
            );
          }
          state = state.copyWith(isLoading: false);
          return;
        }
      }

      // Create post
      final response = await _pageRepository.createPost(
        content,
        publicUrl,
        postType,
      );

      if (response.success && ctx.mounted) {
        final post = PostModel.fromJson(response.data['data']);
        wayaPostCache.cache(post.id, post);

        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: const Text('Post created successfully!'),
            backgroundColor: WayaColors.primary,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: "Undo",
              onPressed: () => deletePost(
                ctx,
                postId: post.id,
                userId: ConversationState.self.id,
                notify: false,
              ),
            ),
          ),
        );

        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
        // print("Response: ${response.data['message']}");
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(response.data['message'] ?? 'Failed to create post'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
        // WayaUtils.showModalSheet(
        //   ctx,
        //   child: WayaErrorDialog(
        //     title: response.data['message'] ?? 'Failed to create post',
        //   ),
        // );
      }
    } catch (e) {
      print("Response: $e}");
      WayaUtils.showModalSheet(
        ctx,
        child: WayaErrorDialog(title: e.toString()),
      );
      state = state.copyWith(isLoading: false);
    }
  }

  Future<PostModel?> repostPost(BuildContext context, PostModel post) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.repost(
        post.originalPostId ?? post.id,
      );

      if (response.success) {
        final repostedPost = PostModel.fromJson(response.data['data']);
        wayaPostCache.cache(repostedPost.id, repostedPost);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('This post has been reposted successfully!'),
              backgroundColor: WayaColors.primary,
              duration: const Duration(seconds: 1),
              action: SnackBarAction(
                label: "Undo",
                onPressed: () => deletePost(
                  context,
                  postId: repostedPost.id,
                  userId: ConversationState.self.id,
                  notify: false,
                ),
              ),
            ),
          );
        }

        state = state.copyWith(isLoading: false);
        return repostedPost;
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }

    return null;
  }

  Future<PostModel?> repostPostWithContent(
    BuildContext context,
    PostModel post,
    String comment,
  ) async {
    try {
      print("Comment: $comment");
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.repostWithComment(
        post.originalPostId ?? post.id,
        comment,
      );

      // print("Response: rrr ${response.data}");
      if (response.success) {
        // print("Response: ttt ${response.data}");
        final repostedPost = PostModel.fromJson(response.data['data']);
        wayaPostCache.cache(repostedPost.id, repostedPost);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('This post has been reposted successfully!'),
              backgroundColor: WayaColors.primary,
              duration: const Duration(seconds: 1),
              action: SnackBarAction(
                label: "Undo",
                onPressed: () => deletePost(
                  context,
                  postId: repostedPost.id,
                  userId: ConversationState.self.id,
                  notify: false,
                ),
              ),
            ),
          );
        }

        state = state.copyWith(isLoading: false);
        return repostedPost;
      } else {
        // print("Error reposting with content: ${response.message}");
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      //  print("Error reposting with content: $e");
      state = state.copyWith(isLoading: false);
    }

    return null;
  }

  Future<PostModel?> editRepostPostWithContent(
    BuildContext context,
    PostModel post,
    String comment,
  ) async {
    try {
      print("Comment: $comment");
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.editPost(
        comment,
        [],
        "public",
        post.id,
      );
      // print("Response: rrr ${response.data}");
      if (response.success) {
        // print("Response: ttt ${response.data}");
        final repostedPost = PostModel.fromJson(response.data['data']);
        wayaPostCache.cache(repostedPost.id, repostedPost);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('This post has been reposted successfully!'),
              backgroundColor: WayaColors.primary,
              duration: const Duration(seconds: 1),
              action: SnackBarAction(
                label: "Undo",
                onPressed: () => deletePost(
                  context,
                  postId: repostedPost.id,
                  userId: ConversationState.self.id,
                  notify: false,
                ),
              ),
            ),
          );
        }

        state = state.copyWith(isLoading: false);
        return repostedPost;
      } else {
        // print("Error reposting with content: ${response.message}");
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      //  print("Error reposting with content: $e");
      state = state.copyWith(isLoading: false);
    }

    return null;
  }

  Future<void> createPagePost(
    BuildContext ctx,
    String content,
    String postType,
    List<XFile> images,
    String pageId,
  ) async {
    final urls = <UploadedImage>[];
    final publicUrl = <String>[];

    try {
      state = state.copyWith(isLoading: true);

      // Get upload URLs
      for (final image in images) {
        final uploadImageResponse = await _pageRepository.getUploadImage(
          image.name,
        );
        final mediaUploadModel = MediaUploadModel.fromJson(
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

      // Upload images
      for (final url in urls) {
        final file = File(url.file);
        final putImageResponse = await _pageRepository.putImage(url.url, file);

        if (!putImageResponse.success && ctx.mounted) {
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Failed to create post'),
                backgroundColor: WayaColors.error,
                duration: Duration(seconds: 2),
              ),
            );
          }
          state = state.copyWith(isLoading: false);
          return;
        }
      }

      // Create page post
      final response = await _pageRepository.createPagePost(
        content,
        publicUrl,
        postType,
        pageId,
      );

      if (response.success) {
        final post = PostModel.fromJson(response.data['data']);
        final previous = state.getAllPost;
        wayaPostCache.cache(post.id, post);

        state = state.copyWith(
          getAllPost: [post, ...(previous ?? [])],
          isLoading: false,
        );

        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: const Text('Post created successfully!'),
              backgroundColor: WayaColors.primary,
              duration: const Duration(seconds: 2),
              action: SnackBarAction(
                label: "Undo",
                onPressed: () => deletePost(
                  ctx,
                  postId: post.id,
                  userId: ConversationState.self.id,
                  notify: false,
                ),
              ),
            ),
          );
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> deletePage(BuildContext ctx, {required String pageId}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.deletePage(pageId);

      if (response.success) {
        wayaPageCache.deleteItem(pageId);
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Page deleted successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
        state = state.copyWith(isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> sharePost(BuildContext ctx, {required String postId}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.sharePost(postId);

      if (response.success) {
        await getSinglePost(postId);
      }

      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> bookmarkPost(BuildContext ctx, {required String postId}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.bookMarkPost(postId);

      if (response.success) {
        await getSinglePost(postId);
        WayaSnackBar.showToast('Post bookmarked successfully!');
        state = state.copyWith(isLoading: false);
        return true;
      }

      state = state.copyWith(isLoading: false);
      return response.success;
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
    return false;
  }

  Future<bool> likePost(
    BuildContext ctx, {
    required String postId,
    required String userId,
  }) async {
    try {
      final response = await _pageRepository.likePost(postId);

      if (response.success && ctx.mounted) {
        await getSinglePost(postId);
      }

      return response.success;
    } catch (_) {}

    return false;
  }

  Future<bool> unlikePost(BuildContext ctx, {required String postId}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.unlikePost(postId);

      if (response.success) {
        await getSinglePost(postId);
        state = state.copyWith(isLoading: false);
        return response.success;
      }

      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
    return false;
  }

  Future<void> editPost(
    BuildContext ctx,
    String content,
    String postType,
    List<XFile> images,
    String postId,
    List<String>? previouslySelectedMedia,
  ) async {
    final urls = <UploadedImage>[];
    final publicUrl = <String>[];

    try {
      state = state.copyWith(isLoading: true);

      // Get upload URLs for new images
      for (final image in images) {
        final uploadImageResponse = await _pageRepository.getUploadImage(
          image.name,
        );
        final mediaUploadModel = MediaUploadModel.fromJson(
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

      // Upload new images
      for (final url in urls) {
        final file = File(url.file);
        final putImageResponse = await _pageRepository.putImage(url.url, file);

        if (!putImageResponse.success && ctx.mounted) {
          state = state.copyWith(isLoading: false);
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Failed to edit post'),
                backgroundColor: WayaColors.error,
                duration: Duration(seconds: 2),
              ),
            );
          }
          return;
        }
      }

      // Add previously selected media
      if (previouslySelectedMedia != null) {
        publicUrl.addAll([...previouslySelectedMedia]);
      }

      // Edit post
      final response = await _pageRepository.editPost(
        content,
        publicUrl,
        postType,
        postId,
      );

      if (response.success && ctx.mounted) {
        await getSinglePost(postId);
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Post updated successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getPopularPosts() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.fetchPopularPost();

      if (response.success) {
        final responseModel = PagePopularPostModel.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(
          pagePopularPostDocs: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getPageMember(String pageId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getPageMembers(pageId);

      if (response.success) {
        bool isAdmin = false;

        final responseModel = GetPageMemberModel.fromJson(response.data);
        for (var model in responseModel.data?.docs ?? <GetPageMemberDocs>[]) {
          print(model.toJson());
          if (ConversationState.self.id == model.userId &&
              model.role?.toLowerCase() == 'admin') {
            isAdmin = true;
          }
        }
        state = state.copyWith(
          getPageMemberDocs: responseModel.data?.docs,
          isLoading: false,
          isAdmin: isAdmin,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> removeTeamMember(
    BuildContext ctx,
    String memberId,
    String pageId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.removePageTeamMember(
        pageId,
        memberId,
      );

      if (response.success && ctx.mounted) {
        await getPageMember(pageId);
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Member removed successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getRecommendedPages() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getRecommendedPages();

      if (response.success) {
        final responseModel = PagesUsersFollowModel.fromJson(response.data);
        wayaPageCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(
          recommendedPages: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getPageFollowers(String pageId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getFollowers(pageId);
      print('i am Hello ${response.responseCodeError}');
      if (response.success) {
        print('i am success');
        final responseModel = PageFollowerModel.fromJson(response.data);
        state = state.copyWith(
          pageFollowerDocs: responseModel.data?.docs,
          isLoading: false,
        );
        print("hello ${state.pageFollowerDocs?.length}");
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      print("hello $e");
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getAllPages() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getAllPagesSearch();

      if (response.success) {
        final responseModel = PagesUsersFollowModel.fromJson(response.data);
        wayaPageCache.cacheAll(responseModel.data?.docs ?? []);
        state = state.copyWith(
          recommendedPages: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getPageInvitation() async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getPageInvitation();

      if (response.success) {
        final responseModel = PageInvitationModel.fromJson(response.data);
        state = state.copyWith(
          pageInvitationModelDocs: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> acceptPageInvitation(
    BuildContext ctx,
    String invitationId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.acceptPageInvitation(invitationId);

      if (response.success) {
        await getPageInvitation();
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Invitation accepted successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> rejectPageInvitation(
    BuildContext ctx,
    String invitationId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.rejectPageInvitation(invitationId);

      if (response.success) {
        await getPageInvitation();
        if (ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Invitation declined successfully!'),
              backgroundColor: WayaColors.primary,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> inviteTeamMember(
    BuildContext ctx,
    String role,
    String pageId,
    String memberId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.inviteUserToPage(
        role,
        pageId,
        memberId,
      );
      await getPageMember(pageId);
      state = state.copyWith(isLoading: false);
      print(response.data.toString());
      return response.success;
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }

    return false;
  }

  Future<void> getPageMedia(String pageId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.getPageMedia(pageId);

      if (response.success) {
        final responseModel = PageMediaModel.fromJson(response.data);
        state = state.copyWith(
          pageMediaModelDocs: responseModel.data?.docs,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> updateTeamMember(
    BuildContext ctx,
    String role,
    String pageId,
    String memberId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.updateTeamMember(
        role,
        pageId,
        memberId,
      );
      await getPageMember(pageId);
      state = state.copyWith(isLoading: false);
      return response.success;
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }

    return false;
  }

  Future<bool> updatePageSetting(
    BuildContext ctx,
    bool isOpen,
    bool everyoneCanComment,
    bool adminsCanCreate,
    String pageId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.updatePageSetting(
        isOpen,
        everyoneCanComment,
        adminsCanCreate,
        pageId,
      );

      if (response.success && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              'Page setting updated successfully!',
              style: TextStyle(
                fontFamily: WayaConstants.fontFamily,
                fontSize: 12.sp,
              ),
            ),
            backgroundColor: WayaColors.primary,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      state = state.copyWith(isLoading: false);
      return response.success;
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }

    return false;
  }

  Future<bool> updatePageGeneralSettings(
    bool isEveryOneAllowFollow,
    bool isEveryOneAllowComment,
  ) async {
    try {
      final response = await _pageRepository.updatePageGeneralSettings(
        isEveryOneAllowFollow,
        isEveryOneAllowComment,
      );
      return response.success;
    } catch (_) {}

    return false;
  }

  Future<(bool, bool)> getPageGeneralSettings() async {
    try {
      final response = await _pageRepository.getPageGeneralSettings();

      if (response.success) {
        return (
          response.data["data"]["allowComments"] as bool,
          response.data["data"]["allowFollow"] as bool,
        );
      }
      return (false, false);
    } catch (_) {}
    return (false, false);
  }

  Future<bool> updatePostSettings(
    bool isOldPublic,
    bool isNewPublic,
    bool whoCanComment,
  ) async {
    try {
      final response = await _pageRepository.updatePostSettings(
        isOldPublic,
        isNewPublic,
        whoCanComment,
      );
      return response.success;
    } catch (_) {}

    return false;
  }

  Future<void> getJoinRequest(String groupId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.joinRequest(groupId);
      state = state.copyWith(isLoading: false);
      print("old stuff");

      if (response.success) {
        print("old stuff ${response.data}");
        final rawDocs = response.data?['data']?['docs'];
        final parsed = <PageFollowRequestModel>[];
        print("old stuff $rawDocs");
        if (rawDocs is List) {
          for (final item in rawDocs) {
            try {
              var model = PageFollowRequestModel.fromJson(
                (item as Map).cast<String, dynamic>(),
              );
              //  print("old stuff   tttt $rawDocs");
              // if (ConversationState.self.id == model.followerId) {
              //   print("old stuff  ddddddddd find");
              //   isAdmin = true;
              // }
              parsed.add(model);
            } catch (e) {
              print("object $e");
              // skip malformed item
            }
          }
        }

        state = state.copyWith(joinRequestDocs: parsed);
      } else {
        if (WayaNav.context.mounted) {
          // WayaUtils.showModalSheet(
          //   WayaNav.context,
          //   child: WayaErrorDialog(title: response.responseCodeError ?? ''),
          // );
        }
      }
    } catch (e) {
      print("object $e");
    }
  }

  Future<(bool, bool, bool)> getPostSettings() async {
    try {
      final response = await _pageRepository.getPostSettings();

      if (response.success) {
        return (
          response.data["data"]["oldPostprivacy"] == "public",
          response.data["data"]["newPostprivacy"] == "public",
          response.data["data"]["whoCanComment"] == "public",
        );
      }
      return (false, false, false);
    } catch (_) {}
    return (false, false, false);
  }

  Future<bool> updatePageViewCount(String pageId) async {
    final response = await _pageRepository.updatePageViewCount(pageId);
    return response.success;
  }

  Future<void> approveRequest(
    BuildContext ctx,
    String followerId,
    String pageId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.approveJoinRequest(
        pageId,
        followerId,
      );
      state = state.copyWith(isLoading: false);
      print("response kkkk ${response.responseCodeError}");
      print("response kkkk ${response.message}");
      print("response kkkk ${response.statusCode}");
      if (response.success && ctx.mounted) {
        getJoinRequest(pageId);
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
    } catch (e) {
      print("error $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> rejectRequest(
    BuildContext ctx,
    String followerId,
    String pageId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _pageRepository.rejectJoinRequest(
        pageId,
        followerId,
      );
      state = state.copyWith(isLoading: false);
      print("response kkkk ${response.data}");
      if (response.success) {
        getJoinRequest(pageId);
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
}
