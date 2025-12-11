import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:wayagram/core/components/components.dart';

import 'package:wayagram/core/theme/extension/colors_extension.dart';

import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/explore/vm/search_friend_vm.dart';

import 'package:wayagram/features/explore/search/widgets/user_widget.dart';
import 'package:wayagram/shared/features/user/widget/profile_picture.dart';

class SearchFriendsFollower extends ConsumerStatefulWidget {
  static const route = "/search-new";
  const SearchFriendsFollower({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SearchState();
}

class _SearchState extends ConsumerState<SearchFriendsFollower> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(searchFriendVmProvider.notifier).getSearchFriendFollower();
    });
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    //  searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final viewModel = ref.watch(searchFriendVmProvider);

    return WayaScaffold(
      isLoading: false,
      backgroundColor: theme.colorScheme.scaffoldColor,
      appBar: AppBar(
        leading: WayaBackButton(onTap: () => WayaNav.goBack()),
        actions: [
          //? filter icon
          // Align(
          //   alignment: Alignment.topRight,
          //   child: PopupMenuButton(
          //     onSelected: (value) {},
          //     position: PopupMenuPosition.under,
          //     itemBuilder: (context) {
          //       return [
          //         ...myFilterList.map((e) {
          //           return PopupMenuItem<int>(
          //             value: 1,
          //             child: _buildActionNav(
          //               context: context,
          //               onTap: () {
          //                 print("ontap is here ${e.text}");
          //                 selectPresentTap(e);
          //                 WayaNav.goBack();
          //                 // postNotifier.updateFilter(e.text);
          //               },
          //               asset: WayaAssets.icons.mComments.svg(
          //                 colorFilter: ColorFilter.mode(
          //                   wayaTheme.colorScheme.customBlack,
          //                   BlendMode.srcIn,
          //                 ),
          //                 height: 20,
          //               ),
          //               text: e.text,
          //               isActive: e.isActive,
          //               color: wayaTheme.colorScheme.customBlack,
          //             ),
          //           );
          //         }),
          //       ];
          //     },
          //     child: Align(
          //       alignment: Alignment.center,
          //       child: Container(
          //         //  margin: EdgeInsets.only(right: 20.w),
          //         width: 60.w,
          //         height: 45.h,
          //         padding: REdgeInsets.symmetric(
          //           vertical: 8.dg,
          //           horizontal: 12.dg,
          //         ),
          //         decoration: BoxDecoration(
          //           color: wayaTheme.colorScheme.greyColor100,
          //           border: Border.all(
          //             color: wayaTheme.colorScheme.greyColor300,
          //             width: 1.5,
          //           ),
          //           borderRadius: BorderRadius.circular(8.r),
          //         ),
          //         child: WayaAssets.icons.actionFilter.svg(
          //           colorFilter: ColorFilter.mode(
          //             wayaTheme.colorScheme.greyColor400,
          //             BlendMode.srcIn,
          //           ),
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          // Gap(5.w),
        ],
        title: WayaTextFormField(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          onChanged: ref.read(searchFriendVmProvider.notifier).searchFriends,
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.greyColor400),
          controller: searchController,
          hintText: 'Search Friends and Follower',
          maxLength: 40,
          counterText: '',
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),

          // Some space.
          // const SizedBox(height: 10),

          //? Now for the data on services.
          if (viewModel.searchFriendFollower.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  "No results found.",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.greyColor400,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: viewModel.searchFriendFollower.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  var model = viewModel.searchFriendFollower[index];
                  return SizedBox(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => WayaNav.toNamed(
                          WayaAppRoutes.getProfileRoute(model.id, 'profile'),
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        splashColor: theme.colorScheme.primary.withAlpha(30),
                        focusColor: const Color.fromARGB(
                          255,
                          179,
                          173,
                          170,
                        ).withAlpha(30),
                        highlightColor: theme.colorScheme.primary.withAlpha(30),
                        child: Card(
                          elevation: 0,
                          child: Container(
                            padding: const EdgeInsets.only(
                              left: 10,
                              right: 10,
                              bottom: 15,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 0,
                                    right: 0,
                                  ),
                                  leading: ChatProfilePicture(
                                    user: model.user,
                                    radius: 20.h,
                                    showActive: false,
                                  ),
                                  horizontalTitleGap: 5.w,
                                  title: Row(
                                    children: [
                                      //? The fullname of the user in question.
                                      Expanded(
                                        child: Text(
                                          model.fullname,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),

                                      // Infinite space.
                                      SizedBox(width: 10.w),

                                      //? Only show this when the user in question is not
                                      //? the current user.
                                    ],
                                  ),
                                  subtitle: Text(
                                    model.userName != null
                                        ? '@${model.userName}'
                                        : 'ID: ${model.id}',
                                    style: theme.textTheme.bodySmall!.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: theme.colorScheme.greyColor500,
                                    ),
                                  ),
                                ),
                                //? This is the user's bio.
                                Text(
                                  model.bio ?? '',
                                  style: theme.textTheme.displaySmall!.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: theme.colorScheme.greyColor500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
