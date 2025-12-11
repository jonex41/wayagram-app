import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/modals/group_chat.dart';
import 'package:wayagram/features/chat/model/default.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/shared/features/chat/widget/empty_conversation.dart';
import 'package:wayagram/shared/features/follow/notifier/self.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';
import 'package:wayagram/shared/features/user/resource/user_resource.dart';
import 'package:wayagram/shared/features/user/widget/search.dart';
import 'package:wayagram/shared/features/user/widget/social.dart';

class StartConversationModal extends StatefulWidget {
  const StartConversationModal({super.key});

  @override
  State<StartConversationModal> createState() => _StartConversationModalState();
}

class _StartConversationModalState extends State<StartConversationModal>
    with SingleTickerProviderStateMixin {
  /// The user that this conversation should be with.
  UserDetailsModel? _peer;
  final handler = WayaObservableScrollController();
  final selection = ValueNotifier<List<UserDetailsModel>>([]);
  AnimationController? animationController;

  @override
  void initState() {
    super.initState();
    try {
      animationController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 150),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final theme = Theme.of(context);

    //? This is fine.
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: size.width,
        child: Consumer(
          builder: (context, ref, _) {
            final notifier = ref.read(conversationProvider.notifier);

            //? This is fine.
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: _peer != null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              mainAxisSize: _peer != null ? MainAxisSize.min : MainAxisSize.max,
              children: [
                //? First, the title of the popup.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* The title.
                    Text(
                      "Send New Message",
                      style: theme.textTheme.headlineLarge,
                    ),

                    //* The dismiss button.
                    IconButton(
                      onPressed: () => WayaNav.goBack(result: null),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.all(2),
                        backgroundColor: theme.colorScheme.greyColor200,
                      ),
                      icon: WayaAssets.icons.actonDismiss.svg(
                        colorFilter: ColorFilter.mode(
                          theme.colorScheme.black,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),

                // Some space.
                const Gap(10),
                if (_peer != null) ...[
                  const Gap(70),
                  const CircularProgressIndicator(),
                  const Gap(10),
                  Text(
                    "Creating conversation...",
                    style: theme.textTheme.headlineLarge,
                  ),
                  const Gap(70),
                ] else ...[
                  //? This is fine.
                  UserSearchBarWidget(
                    onSelect: (users) {
                      //? This is fine.
                      notifier
                          .startChat(
                            ChatType.personal,
                            users.map((user) => user.id).toList(),
                          )
                          .then((chat) {
                            //? Leave here.
                            WayaNav.goBack();

                            //? Stop if we could not make this chat.
                            if (chat == null) return;

                            //? If we could make this chat...
                            final chatNotifier = ref.read(
                              chatProvider(chat.id).notifier,
                            );
                            chatNotifier.setChat(chat);
                            WayaNav.toNamed(
                              WayaAppRoutes.getSingleChatRoute(chat.id),
                            );
                          })
                          .catchError((_) {
                            //? Leave here.
                            WayaNav.goBack();
                          });

                      //? After starting the conversation...
                      setState(() {
                        _peer = users.first;
                      });
                    },
                    hintText: "Search friends",
                  ),

                  // Some  space.
                  Gap(10.h),

                  //? The button to start a group chat.
                  InkWell(
                    onTap: () async {
                      WayaNav.goBack();
                      await WayaUtils.showModalSheet(
                        context,
                        child: StartConversationGroupModal(),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    splashColor: theme.colorScheme.primary.withAlpha(30),
                    focusColor: theme.colorScheme.primary.withAlpha(30),
                    highlightColor: theme.colorScheme.primary.withAlpha(30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      spacing: 10.w,
                      children: [
                        //* First, the child that is supposed to be for the icon.
                        Container(
                          padding: EdgeInsets.all(15.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.primary50,
                          ),
                          child: WayaAssets.icons.notifGroupRequest.svg(
                            height: 24.h,
                            width: 24.h,
                          ),
                        ),

                        //* Second, the button for creating
                        Text(
                          "Create a new group",
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),

                  // Some  space.
                  Gap(15.h),

                  //? After this, a list of users you are following.
                  ValueListenableBuilder(
                    valueListenable: myFollowProvider,
                    builder: (context, state, _) => Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: myFollowProvider,
                        builder: (context, followState, _) => Stack(
                          children: [
                            SingleChildScrollView(
                              physics: followState.friends.isEmpty
                                  ? const NeverScrollableScrollPhysics()
                                  : const BouncingScrollPhysics(),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  //? First, the title of the popup.

                                  //? Next, our list of users to send this to.
                                  if (followState.friends.isNotEmpty)
                                    ...List.generate(followState.friends.length, (
                                      index,
                                    ) {
                                      final user = followState.friends[index];

                                      //? Something for a single conversation.
                                      return FutureBuilder<
                                        (UserDetailsModel, SocialProfileModel)?
                                      >(
                                        future: UserResource.getUserDetails(
                                          user,
                                        ),
                                        builder: (context, asyncSnapshot) {
                                          return InkWell(
                                            onTap: () {
                                              //? This is fine.
                                              notifier
                                                  .startChat(
                                                    ChatType.personal,
                                                    [
                                                      asyncSnapshot
                                                              .data
                                                              ?.$1
                                                              .id ??
                                                          "",
                                                    ],
                                                  )
                                                  .then((chat) {
                                                    //? Leave here.
                                                    WayaNav.goBack();

                                                    //? Stop if we could not make this chat.
                                                    if (chat == null) return;

                                                    //? If we could make this chat...
                                                    final chatNotifier = ref
                                                        .read(
                                                          chatProvider(
                                                            chat.id,
                                                          ).notifier,
                                                        );
                                                    chatNotifier.setChat(chat);
                                                    WayaNav.toNamed(
                                                      WayaAppRoutes.getSingleChatRoute(
                                                        chat.id,
                                                      ),
                                                    );
                                                  })
                                                  .catchError((_) {
                                                    //? Leave here.
                                                    WayaNav.goBack();
                                                  });

                                              //? After starting the conversation...
                                              setState(() {
                                                _peer = asyncSnapshot.data?.$1;
                                              });
                                            },
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            splashColor: theme
                                                .colorScheme
                                                .primary
                                                .withAlpha(30),
                                            focusColor: theme
                                                .colorScheme
                                                .primary
                                                .withAlpha(30),
                                            highlightColor: theme
                                                .colorScheme
                                                .primary
                                                .withAlpha(30),
                                            child: Container(
                                              margin: index == 0
                                                  ? EdgeInsets.zero
                                                  : EdgeInsets.only(top: 5.h),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: asyncSnapshot.hasData
                                                  ? SocialUserWidget(
                                                      user: asyncSnapshot
                                                          .data!
                                                          .$1,
                                                    )
                                                  : const SizedBox(),
                                            ),
                                          );
                                        },
                                      );
                                    })
                                  else ...[
                                    // Finally, some bottomless space.
                                    const Gap(70),

                                    //? Empty conversations
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 17,
                                        ),
                                        child: EmptyConversationsWidget(
                                          title: "No Friends Yet",
                                          text:
                                              "Follow your friends that follow you on Wayagram to get started",
                                        ),
                                      ),
                                    ),
                                  ],
                                  const Gap(120),
                                ],
                              ),
                            ),

                            // ValueListenableBuilder(
                            //   valueListenable: selection,
                            //   builder: (context, choices, _) => Positioned(
                            //     bottom: 0,
                            //     width: size.width - 32,
                            //     child: SizeTransition(
                            //       axis: Axis.vertical,
                            //       sizeFactor: Tween<double>(begin: 0, end: 1).animate(
                            //         CurvedAnimation(
                            //           curve: Curves.decelerate,
                            //           parent: animationController!,
                            //         ),
                            //       ),
                            //       child: Container(
                            //         color: theme.colorScheme.scaffoldColor2,
                            //         padding: const EdgeInsets.all(10),
                            //         child: WayaProgressiveButton(
                            //           notifier: loadingController,
                            //           callback: () async {
                            //             if (!mounted) return;
                            //             WayaNav.goBack();
                            //             WayaNav.to<ChatModel?>(
                            //               CreateConversationGroupScreen(
                            //                 users: selection.value,
                            //               ),
                            //             );
                            //           },
                            //           text: "Add ${choices.length} members",
                            //         ),
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),

                      //  WayaPaginatedListView(
                      //   shouldFetch: !state.isLoadingFollowing,
                      //   isAtEnd: !state.followingHasNextPage,
                      //   nextPage: state.followingPage,
                      //   itemCount: state.following.length,
                      //   handler: handler,
                      //   getPage: (page) => myFollowProvider.getUsersFollowing(),
                      //   builder: (context, index) => WayaFutureSubscriber(
                      //     future: state.following[index].getOtherUser(),
                      //     builder: (context, data) => data == null
                      //         ? const SizedBox()
                      //         : InkWell(
                      //             onTap: () {
                      //               //? This is fine.
                      //               notifier.startChat(
                      //                   ChatType.personal, [data.$1.id]).then(
                      //                 (chat) {
                      //                   //? Leave here.
                      //                   WayaNav.goBack();

                      //                   //? Stop if we could not make this chat.
                      //                   if (chat == null) return;

                      //                   //? If we could make this chat...
                      //                   final chatNotifier = ref
                      //                       .read(chatProvider(chat.id).notifier);
                      //                   chatNotifier.setChat(chat);
                      //                   WayaNav.toNamed(
                      //                       WayaAppRoutes.getSingleChatRoute(
                      //                           chat.id));
                      //                 },
                      //               ).catchError(
                      //                 (_) {
                      //                   //? Leave here.
                      //                   WayaNav.goBack();
                      //                 },
                      //               );

                      //               //? After starting the conversation...
                      //               setState(() {
                      //                 _peer = data.$1;
                      //               });
                      //             },
                      //             borderRadius: BorderRadius.circular(10),
                      //             splashColor:
                      //                 theme.colorScheme.primary.withAlpha(30),
                      //             focusColor:
                      //                 theme.colorScheme.primary.withAlpha(30),
                      //             highlightColor:
                      //                 theme.colorScheme.primary.withAlpha(30),
                      //             child: Container(
                      //               margin: index == 0
                      //                   ? EdgeInsets.zero
                      //                   : EdgeInsets.only(top: 5.h),
                      //               decoration: BoxDecoration(
                      //                 borderRadius: BorderRadius.circular(10),
                      //               ),
                      //               child: SocialUserWidget(user: data.$1),
                      //             ),
                      //           ),
                      //   ),
                      // ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
