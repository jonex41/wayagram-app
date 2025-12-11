import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/controller/debug_console.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/pages/data/model/get_all_pages.dart';
import 'package:wayagram/features/pages/data/model/pages_users_follow_model.dart';
import 'package:wayagram/features/pages/data/repo/page_repository.dart';
import 'package:wayagram/features/post/model/get_all_post.dart';
import 'package:wayagram/shared/cache/page.dart';
import 'package:wayagram/shared/cache/post.dart';
import 'package:wayagram/shared/features/file/repo/waya_file_repository.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';
import 'package:wayagram/shared/features/pages/state/page_state.dart';

part 'page_notifier.g.dart';

@riverpod
class PageNotifier extends _$PageNotifier {
  static const int limit = 3000;
  late final PageRepository _repo;

  @override
  PageState build() {
    _repo = PageRepository();
    return const PageState();
  }

  /// Retrieves all pages associated with a specific user
  Future<List<PageModel>> getCreatedPages() async {
    final result = <PageModel>[];

    if (state.isLoading) return state.createdPages;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repo.getAllPages(
        ConversationState.self.id,
        state.createdPage,
        limit,
      );

      if (!response.success) {
        state = state.copyWith(isLoading: false, error: 'Failed to load pages');
        return state.createdPages;
      }

      final responseModel = PagesUsersFollowModel.fromJson(response.data);

      if (state.createdPage > 1) {
        result.addAll(state.createdPages);
      }

      final newPages = responseModel.data?.docs ?? [];
      result.addAll(newPages);
      wayaPageCache.cacheAll(newPages);

      state = state.copyWith(
        createdPages: result,
        createdPage: responseModel.data?.nextPage?.toInt() ?? 1,
        hasMoreCreatedPages: responseModel.data?.hasNextPage ?? true,
        totalCreatedPages: responseModel.data?.totalDocs?.toInt() ?? 0,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error loading pages: ${e.toString()}',
      );

      WayaDebugConsoleController.instance.addException(
        WayaDebugHelpers.getMessage(e),
        e,
        WayaDebugEventModule.pages,
        WayaDebugHelpers.getStackTrace(e),
      );
    }

    return result;
  }

  Future<List<PageModel>> getMyPages() async {
    final result = <PageModel>[];

    if (state.isLoading) return state.createdPages;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repo.getAllManagedPages(state.createdPage, limit);

      if (!response.success) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load managed pages',
        );
        return state.createdPages;
      }

      final responseModel = GetAllPages.fromJson(response.data);

      if (state.createdPage > 1) {
        result.addAll(state.createdPages);
      }

      final newPages = responseModel.data?.docs ?? [];
      result.addAll(newPages);
      wayaPageCache.cacheAll(newPages);

      state = state.copyWith(
        createdPages: result,
        createdPage: responseModel.data?.nextPage?.toInt() ?? 1,
        hasMoreCreatedPages: responseModel.data?.hasNextPage ?? true,
        totalCreatedPages: responseModel.data?.totalDocs?.toInt() ?? 0,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error loading managed pages: ${e.toString()}',
      );
    }

    return result;
  }

  Future<List<PageModel>> getManagedPages() async {
    final result = <PageModel>[];

    if (state.isLoading) return state.createdPages;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repo.getAllManagedPages(state.createdPage, limit);

      if (!response.success) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load managed pages',
        );
        return state.createdPages;
      }

      final responseModel = PagesUsersFollowModel.fromJson(response.data);

      if (state.createdPage > 1) {
        result.addAll(state.createdPages);
      }

      final newPages = responseModel.data?.docs ?? [];
      result.addAll(newPages);
      wayaPageCache.cacheAll(newPages);

      state = state.copyWith(
        createdPages: result,
        createdPage: responseModel.data?.nextPage?.toInt() ?? 1,
        hasMoreCreatedPages: responseModel.data?.hasNextPage ?? true,
        totalCreatedPages: responseModel.data?.totalDocs?.toInt() ?? 0,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error loading managed pages: ${e.toString()}',
      );
    }

    return result;
  }

  /// Retrieves a list of pages that the current user follows
  Future<List<PageModel>> getPagesUserFollows() async {
    final result = <PageModel>[];

    if (!state.hasMoreFollowedPages) return state.followedPages;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repo.getPagesAUserFollows(
        state.followedPage,
        limit,
      );

      if (!response.success) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load followed pages',
        );
        return state.followedPages;
      }

      final responseModel = PagesUsersFollowModel.fromJson(response.data);
      if (state.followedPage > 1) {
        result.addAll(state.followedPages);
      }

      final newPages = responseModel.data?.docs ?? [];
      wayaPageCache.cacheAll(newPages);
      result.addAll(newPages);

      state = state.copyWith(
        followedPages: result,
        followedPage: responseModel.data?.nextPage?.toInt() ?? 1,
        hasMoreFollowedPages: responseModel.data?.hasNextPage ?? true,
        totalJoinedPages: responseModel.data?.totalDocs?.toInt() ?? 0,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error loading followed pages: ${e.toString()}',
      );
    }

    return result;
  }

  /// Creates a new page in the application
  Future<PageModel?> createPage(
    String pageName,
    String pageDesc,
    bool pageType,
    String coverImage,
    String profileImage,
    String category,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final coverImageUrl = await WayaFileRepository.instance.uploadFile(
        File(coverImage),
      );
      final profileImageUrl = await WayaFileRepository.instance.uploadFile(
        File(profileImage),
      );

      if (coverImageUrl == null || profileImageUrl == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to upload images',
        );
        WayaSnackBar.showToast(
          "Sorry, we cannot upload your page at this time.",
          showSuccess: false,
        );
        return null;
      }

      final response = await _repo.createPage(
        pageName,
        pageDesc,
        pageType,
        coverImageUrl,
        profileImageUrl,
        category,
      );

      if (response.success) {
        final result = PageModel.fromJson(response.data['data']);
        wayaPageCache.cache(result.id, result);

        state = state.copyWith(
          createdPages: [result, ...state.createdPages],
          isLoading: false,
        );

        WayaSnackBar.showToast("Page created successfully");
        return result;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to create page',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error creating page: ${e.toString()}',
      );
    }

    return null;
  }

  /// Modifies an existing page's information
  Future<bool> editPage(
    String pageName,
    String pageDesc,
    bool pageType,
    String coverImage,
    String profileImage,
    String pageId,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final coverImageUrl = coverImage.startsWith("http")
          ? coverImage
          : await WayaFileRepository.instance.uploadFile(File(coverImage));
      final profileImageUrl = profileImage.startsWith("http")
          ? profileImage
          : await WayaFileRepository.instance.uploadFile(File(profileImage));

      if (coverImageUrl == null || profileImageUrl == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to upload images',
        );
        WayaSnackBar.showToast(
          "Sorry, we cannot upload your page at this time.",
          showSuccess: false,
        );
        return false;
      }

      final response = await _repo.editPage(
        pageName,
        pageDesc,
        pageType,
        coverImageUrl,
        profileImageUrl,
        pageId,
      );

      if (response.success) {
        final result = PageModel.fromJson(response.data["data"]);
        final found = state.createdPages.indexWhere(
          (page) => page.id == pageId,
        );
        wayaPageCache.cache(result.id, result);

        if (!found.isNegative) {
          final updatedPages = [...state.createdPages];
          updatedPages[found] = result;

          state = state.copyWith(createdPages: updatedPages, isLoading: false);
        } else {
          state = state.copyWith(isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false, error: 'Failed to edit page');
      }

      return response.success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error editing page: ${e.toString()}',
      );
    }

    return false;
  }

  /// Deletes a page with the specified page ID from the system
  Future<bool> deletePage(String pageId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repo.deletePage(pageId);

      if (response.success) {
        final found = state.createdPages.indexWhere(
          (page) => page.id == pageId,
        );
        wayaPageCache.deleteItem(pageId);

        if (!found.isNegative) {
          final updatedPages = [...state.createdPages];
          updatedPages.removeAt(found);

          state = state.copyWith(createdPages: updatedPages, isLoading: false);
        } else {
          state = state.copyWith(isLoading: false);
        }

        WayaSnackBar.showToast("Page deleted successfully");
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to delete page',
        );
      }

      return response.success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error deleting page: ${e.toString()}',
      );
    }

    return false;
  }

  /// Follows a specific page using its ID
  Future<bool> followPage(String pageId) async {
    try {
      final response = await _repo.followPage(pageId);

      if (response.success) {
        resetFollowedPages();
        await getPagesUserFollows();
        await getSinglePage(pageId);
        WayaSnackBar.showToast(response.message ?? "request successful");
      }

      return response.success;
    } catch (e) {
      state = state.copyWith(error: 'Error following page: ${e.toString()}');
      return false;
    }
  }

  /// Retrieves a single page from the database using its unique identifier
  Future<PageModel?> getSinglePage(String pageId) async {
    try {
      final response = await _repo.getSinglePage(pageId);

      if (response.success) {
        print(response.data);
        final responseModel = PagesUsersFollowModel.fromJson(response.data);
        wayaPageCache.cacheAll(responseModel.data?.docs ?? []);
       // state = state.copyWith(a);
        return responseModel.data?.docs?.first;
      }
    } catch (e) {
      state = state.copyWith(
        error: 'Error loading single page: ${e.toString()}',
      );
    }

    return null;
  }

  /// Refreshes the specified post's data asynchronously
  Future<void> refreshPost(String postId) async {
    try {
      final response = await _repo.fetchSinglePost(postId);

      if (response.success) {
        GetAllPost responseModel = GetAllPost.fromJson(response.data);
        wayaPostCache.cacheAll(responseModel.data?.docs ?? []);
      }
    } catch (e) {
      state = state.copyWith(error: 'Error refreshing post: ${e.toString()}');
    }
  }

  Future<bool> removePageMember(String groupId, String memberId) async {
    try {
      final response = await _repo.removePageTeamMember(groupId, memberId);

      if (response.success) {
        final found = state.pageMembers.indexWhere(
          (page) => page.id == groupId,
        );
        wayaPageCache.deleteItem(groupId);

        if (!found.isNegative) {
          final updatedMembers = [...state.pageMembers];
          updatedMembers.removeAt(found);

          state = state.copyWith(pageMembers: updatedMembers);
        }

        WayaSnackBar.showToast("Member removed successfully");
      }

      return response.success;
    } catch (e) {
      state = state.copyWith(error: 'Error removing member: ${e.toString()}');
      return false;
    }
  }

  /// Unfollows a page with the specified ID
  Future<bool> unfollowPage(String pageId) async {
    try {
      final response = await _repo.unFollowPage(pageId);

      if (response.success) {
        final found = state.followedPages.indexWhere(
          (page) => page.id == pageId,
        );

        if (!found.isNegative) {
          final updatedPages = [...state.followedPages];
          updatedPages.removeAt(found);

          state = state.copyWith(followedPages: updatedPages);
        }

        await getSinglePage(pageId);
        WayaSnackBar.showToast("You have unfollowed the page");
      }

      return response.success;
    } catch (e) {
      state = state.copyWith(error: 'Error unfollowing page: ${e.toString()}');
      return false;
    }
  }

  /// Controller function used to reset the ENTIRE thing such that we fetch new data once more
  void reset() {
    resetFollowedPages();
    resetCreatedPages();
  }

  /// Controller function used to reset the followed pages state so that we have a clean slate there
  void resetFollowedPages() {
    state = state.copyWith(
      followedPage: 1,
      hasMoreFollowedPages: true,
      totalJoinedPages: 0,
      followedPages: [],
    );
  }

  /// Controller function used to reset the created pages state so that we have a clean slate there
  void resetCreatedPages() {
    state = state.copyWith(
      createdPage: 1,
      hasMoreCreatedPages: true,
      totalCreatedPages: 0,
      createdPages: [],
    );
  }

  /// Utility function used to check whether or not a user is a member of a page
  bool isMemberOf(String pageId) {
    return state.followedPages.any((page) => page.id == pageId) ||
        state.createdPages.any((page) => page.id == pageId);
  }
}
