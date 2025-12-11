import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/controller/debug_console.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/explore/data/repo/explore_repository.dart';
import 'package:wayagram/features/pages/data/repo/page_repository.dart';
import 'package:wayagram/features/ugt/data/model/ugt_model.dart';
import 'package:wayagram/shared/cache/post.dart';
import 'package:wayagram/shared/features/follow/model/search_model_follower.dart';
import 'package:wayagram/shared/features/follow/notifier/self.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';

part 'search_friend_vm.g.dart';

class SearchFriendState {
  final bool isLoading;

  final List<SearchModelFollower> searchFriendFollower;
  final List<SearchModelFollower> searchFriendFollowerCopy;

  const SearchFriendState({
    required this.searchFriendFollower,
    required this.searchFriendFollowerCopy,
    required this.isLoading,
  });

  static const initial = SearchFriendState(
    searchFriendFollower: [],
    searchFriendFollowerCopy: [],
    isLoading: false,
  );

  SearchFriendState copyWith({
    bool? isLoading,
    String? userId,
    int? cursor,
    bool? hasMore,
    List<SearchModelFollower>? searchFriendFollower,
    List<SearchModelFollower>? searchFriendFollowerCopy,
  }) {
    return SearchFriendState(
      isLoading: isLoading ?? this.isLoading,

      searchFriendFollower: searchFriendFollower ?? this.searchFriendFollower,
      searchFriendFollowerCopy:
          searchFriendFollowerCopy ?? this.searchFriendFollowerCopy,
    );
  }
}

@riverpod
class SearchFriendVm extends _$SearchFriendVm {
  late final ExploreRepository _exploreRepository;
  late final WayaSecureDataSource _secureDataSource;
  late final PageRepository _pageRepository;

  @override
  SearchFriendState build() {
    _exploreRepository = ref.read(exploreRepositoryProvider);
    _secureDataSource = WayaSecureDataSource();
    _pageRepository = PageRepository.instance;

    // Initialize user ID
    _initialize();

    return SearchFriendState.initial;
  }

  void _initialize() async {
    // final userId = await _secureDataSource.getUserId();
    // state = state.copyWith(userId: userId);
  }
  Future<List<SearchModelFollower>> getSearchFriendFollower() async {
    final result = <SearchModelFollower>[];
    var followers = await myFollowProvider.getFollowersOf();
    var following = await myFollowProvider.getUsersFollowing();

    for (var model in followers) {
      var userModel = await model.getOtherUser();
      var user = userModel?.$1;
      var user2 = userModel?.$2;
      result.add(
        SearchModelFollower(
          id: user?.id ?? '',
          firstName: user?.firstName ?? "",
          lastName: user?.lastName ?? "",
          email: user?.email ?? "",
          bio:user2?.bio??"" ,
            user: user,
            userName: user2?.username??"",
          profilePicture: "",
          followerId: model.followerId,
          followingId: model.followingId,
          followedBack: model.followedBack,
          status: model.status,
          //  profilePicture: userModel?.profilePicture,
          createdAt: model?.createdAt ?? DateTime.now(),
          updatedAt: model?.updatedAt ?? DateTime.now(),
        ),
      );
    }
    // for (var model in following) {
    //   var userModel = await model.getOtherUser();
    //   var user = userModel?.$1;
    //   result.add(
    //     SearchModelFollower(
    //       id: user?.id ?? '',
    //       firstName: user?.firstName ?? "",
    //       lastName: user?.lastName ?? "",
    //       email: user?.email ?? "",

    //       profilePicture: "",
    //       followerId: model.followerId,
    //       followingId: model.followingId,
    //       followedBack: model.followedBack,
    //       status: model.status,
    //       //  profilePicture: userModel?.profilePicture,
    //       createdAt: model?.createdAt ?? DateTime.now(),
    //       updatedAt: model?.updatedAt ?? DateTime.now(),
    //     ),
    //   );
    // }
    final uniqueUsers = result.toSet().toList();
    state = state.copyWith(
      searchFriendFollower: uniqueUsers,
      searchFriendFollowerCopy: uniqueUsers,
    );

    return uniqueUsers;
  }

  searchFriends(String query) {
    state = state.copyWith(
        searchFriendFollower: [],
      );
    if (query.isEmpty) {
      state = state.copyWith(
        searchFriendFollower: state.searchFriendFollowerCopy,
      );
      return;
    }
    final filtered = state.searchFriendFollowerCopy.where((element) {
      final fullName = "${element.firstName} ${element.lastName}".toLowerCase();
      //final email = element.email.toLowerCase();
      final searchLower = query.toLowerCase();
      return fullName.contains(searchLower) //|| email.contains(searchLower)
      ;
    }).toList();
    final uniqueUsers = filtered.toSet().toList();
    state = state.copyWith(searchFriendFollower: uniqueUsers);
  }
}
