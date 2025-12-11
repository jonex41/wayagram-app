import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/model/default.dart';
import 'package:wayagram/features/chat/model/member.dart';
import 'package:wayagram/features/chat/model/message.dart';
import 'package:wayagram/features/chat/state/chat_state.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/chat/widget/chat/bubbles/my_bubble_widget.dart';
import 'package:wayagram/features/chat/widget/chat/input.dart';
import 'package:wayagram/features/general_settings/chat_settings/vm.dart';
import 'package:wayagram/shared/cache/chat.dart';
import 'package:wayagram/shared/features/user/widget/profile_picture.dart';

class SingleChatScreen extends ConsumerStatefulWidget {
  static const route = "/conversation/chat";
  final String chatId;

  const SingleChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<SingleChatScreen> createState() => _SingleChatScreenState();
}

class _SingleChatScreenState extends ConsumerState<SingleChatScreen>
    with AutomaticKeepAliveClientMixin {
  final focusNode = FocusNode();
  final handler = WayaObservableScrollController();

  @override
  void initState() {
    super.initState();
    // print("object i am here now");
    _initializeChatScreen();
  }

  @override
  void reassemble() {
    super.reassemble();
    _initializeChatScreen(isReassemble: true);
  }

  @override
  void dispose() {
    _cleanupResources();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  /// Initialize chat screen components and load data
  void _initializeChatScreen({bool isReassemble = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // Setup input controller
        ChatInputController.instance.setRef(ref);

        // Get chat notifier
        final chatNotifier = ref.read(chatProvider(widget.chatId).notifier);

        // Load chat data if needed
        if (chatNotifier.getState().chat == null) {
          await _loadChatData();
        }

        // Load messages
        await chatNotifier.getMessages(true, isReassemble);
      } catch (e) {
        debugPrint('Error initializing chat screen: $e');
      }
    });
  }

  /// Load chat data from the conversation repository
  Future<void> _loadChatData() async {
    try {
      final conversationNotifier = ref.read(conversationProvider.notifier);
      final chatData = await conversationNotifier.getChatDetails(widget.chatId);
      //print("objectMineData ${chatData?.self?.toJson()}");

      if (chatData != null) {
        final chatNotifier = ref.read(chatProvider(widget.chatId).notifier);
        chatNotifier.setChat(chatData);
      } else {
        debugPrint('Chat data not found for ID: ${widget.chatId}');
      }
    } catch (_) {}
  }

  void _cleanupResources() {
    focusNode.dispose();
    handler.dispose();
  }

  /// Start an audio call with the chat participant
  void _startAudioCall() {
    WayaNavigationHelper.showComingSoonModal(true);
  }

  /// Start a video call with the chat participant
  void _startVideoCall() {
    WayaNavigationHelper.showComingSoonModal(true);
  }

  /// Create a new conversation (placeholder)
  Future<ChatModel?> _startConversation() async {
    return null;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ValueListenableBuilder(
      valueListenable: ChatSettingsNotifier.instance,
      builder: (context, redraws, _) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(chatProvider(widget.chatId));

          // Show loading state while chat data is being fetched
          if (state.chat == null) {
            return _buildLoadingState();
          }

          // Setup input controller with chat data
          ChatInputController.instance.setChat(state.chat);

          // Build main chat screen
          return _ChatScreen(
            chatId: widget.chatId,
            state: state,
            focusNode: focusNode,
            handler: handler,
            onStartVideoCall: _startVideoCall,
            onStartAudioCall: _startAudioCall,
            onCreateChat: _startConversation,
          );
        },
      ),
    );
  }

  /// Build loading state widget
  Widget _buildLoadingState() {
    return WayaScaffold(
      isLoading: false,
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final ChatState state;
  final FocusNode focusNode;
  final WayaObservableScrollController handler;
  final VoidCallback onStartVideoCall;
  final VoidCallback onStartAudioCall;
  final Future<ChatModel?> Function() onCreateChat;

  const _ChatScreen({
    required this.chatId,
    required this.state,
    required this.focusNode,
    required this.handler,
    required this.onStartVideoCall,
    required this.onStartAudioCall,
    required this.onCreateChat,
  });

  @override
  ConsumerState<_ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<_ChatScreen> {
  @override
  Widget build(BuildContext context) {
    // Theme and configuration setup
    final theme = Theme.of(context);
    final config = ChatSettingsNotifier.instance;
    final inputController = ChatInputController.instance;
    final themeData = _ChatThemeData.fromConfig(config);

    return PopScope(
      onPopInvokedWithResult: _handlePopInvoked,
      child: WayaScaffold(
        isLoading: false,
        isScrollable: false,
        padding: EdgeInsets.zero,
        resizeToAvoidBottomInset: true,
        backgroundColor: themeData.backgroundColor,
        appBar: _buildAppBar(theme, widget.state.chat!, themeData),
        body: _buildBody(widget.state.chat!, inputController, themeData),
      ),
    );
  }

  /// Handle back navigation and cleanup
  void _handlePopInvoked(bool popping, dynamic result) {
    if (!popping) return;

    // Reset input controller and set chat as inactive
    ChatInputController.instance.reset();
    ref.read(chatProvider(widget.chatId).notifier).setInactive();
  }

  /// Build the app bar with user info and call buttons
  PreferredSizeWidget _buildAppBar(
    ThemeData theme,
    ChatModel chat,
    _ChatThemeData themeData,
  ) {
    return AppBar(
      toolbarHeight: kToolbarHeight,
      leadingWidth: double.infinity,
      backgroundColor: themeData.backgroundColor,
      surfaceTintColor: Colors.transparent,
      leading: Container(
        height: double.infinity,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            WayaBackButton(
              buttonBackgroundColor: themeData.buttonBackgroundColor,
              arrowColor: themeData.arrowColor,
            ),
            const Gap(10),
            Expanded(
              child: InkWell(
                splashColor: theme.colorScheme.primary.withAlpha(30),
                focusColor: theme.colorScheme.primary.withAlpha(30),
                highlightColor: theme.colorScheme.primary.withAlpha(30),
                customBorder: const StadiumBorder(),
                splashFactory: NoSplash.splashFactory,
                onTap: () =>
                    WayaNav.toNamed(WayaAppRoutes.getChatProfile(chat.id)),
                child: ValueListenableBuilder(
                  valueListenable: wayaChatsCache,
                  builder: (context, redraws, _) {
                    final currentChat =
                        wayaChatsCache.getCachedData(widget.chatId) ?? chat;
                    final chatUser = currentChat.other.chatUser;
                    final userStatus = (chatUser?.canSeeOnlineStatus ?? true)
                        ? chatUser?.onlineStatus ?? ChatUserActivity.offline
                        : ChatUserActivity.offline;

                    String? subtitle;
                    if (currentChat.chatType == ChatType.group) {
                      subtitle =
                          "${WayaValueHelper.formatNumber(currentChat.chatMembers.length)} members";
                    } else if (userStatus == ChatUserActivity.online) {
                      subtitle = chatUser!.canSeeOnlineStatus ? "Online" : "";
                    } else if (chatUser?.lastSeen != null &&
                        (chatUser?.canSeeLastSeen ?? false)) {
                      print("i am here ${chatUser?.canSeeLastSeen}");
                      subtitle =
                          "Last seen ${WayaDateHelper.getSocialTimestamp(chatUser!.lastSeen).toLowerCase()}";
                    }

                    return Row(
                      spacing: 5.w,
                      children: [
                        ChatProfilePicture(
                          user:
                              currentChat.other.userData ??
                              ConversationState.self,
                          showActive:
                              currentChat.chatType != ChatType.group &&
                              userStatus == ChatUserActivity.online,
                          lastSeen: currentChat.other.chatUser?.lastSeen,
                          chat: currentChat,
                          radius: 16,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentChat.name ??
                                      currentChat.other.userData?.fullname ??
                                      currentChat.other.chatUser?.displayName ??
                                      "WayaGram User",
                                  maxLines: 1,
                                  style: WayaTextStyles.titleMedium.copyWith(
                                    fontSize: 15.sp,
                                    color: themeData.textColor,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (subtitle != null)
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    style: WayaTextStyles.titleMedium.copyWith(
                                      fontWeight: FontWeight.normal,
                                      overflow: TextOverflow.ellipsis,
                                      color: themeData.grayTextColor,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: IntrinsicHeight(
                child: WayaButton(
                  callback: widget.onStartVideoCall,
                  height: null,
                  color: themeData.buttonBackgroundColor,
                  horizontalPadding: 8,
                  verticalPadding: 8,
                  centerWidget: WayaAssets.icons.cCallVideo.svg(
                    colorFilter: ColorFilter.mode(
                      themeData.arrowColor,
                      BlendMode.srcIn,
                    ),
                    height: 15,
                    width: 15,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: IntrinsicHeight(
                child: WayaButton(
                  callback: widget.onStartAudioCall,
                  height: null,
                  color: themeData.buttonBackgroundColor,
                  horizontalPadding: 8,
                  verticalPadding: 8,
                  centerWidget: WayaAssets.icons.cCallVoice.svg(
                    colorFilter: ColorFilter.mode(
                      themeData.arrowColor,
                      BlendMode.srcIn,
                    ),
                    height: 15,
                    width: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build the main body containing messages and input
  Widget _buildBody(
    ChatModel chat,
    dynamic inputController,
    _ChatThemeData themeData,
  ) {
    return SafeArea(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanUpdate: (details) => widget.focusNode.unfocus(),
        child: Column(
          children: [
            Divider(color: WayaColors.greyColor200, height: 1),
            _buildChatContent(chat, inputController, themeData),
            _buildChatInput(inputController, themeData),
          ],
        ),
      ),
    );
  }

  /// Build chat content area with messages or empty state
  Widget _buildChatContent(
    ChatModel chat,
    dynamic inputController,
    _ChatThemeData themeData,
  ) {
    if (widget.state.messages.isEmpty && widget.state.hasLoaded) {
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WayaAssets.images.cSayHello.image(
              height: 70,
              width: 70,
              fit: BoxFit.cover,
            ),
            const Gap(20),
            Text(
              "Send the first message",
              style: WayaTextStyles.titleLarge.copyWith(
                color: themeData.textColor,
                fontWeight: FontWeight.w700,
                fontSize: 24.sp,
              ),
            ),
            const Gap(10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                chat.chatType == ChatType.group
                    ? "Start the conversation in ${chat.name ?? "Group Chat"} with your friends!"
                    : "Start the conversation with ${chat.other.userData?.fullname ?? chat.other.chatUser?.displayName ?? "WayaGram User"}",
                maxLines: 3,
                textAlign: TextAlign.center,
                style: WayaTextStyles.hintStyle.copyWith(
                  color: themeData.grayTextColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Expanded(
      child: WayaPaginatedListView<MessageModel>(
        handler: widget.handler,
        nextPage: widget.state.page,
        itemCount: widget.state.messages.length,
        isAtEnd: !widget.state.hasNextPage,
        shouldFetch: !widget.state.isLoading,
        direction: Axis.vertical,
        onScroll: (controller) => widget.focusNode.unfocus(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        physics: const AlwaysScrollableScrollPhysics(),
        reverse: true,
        getPage: (page) async =>
            ref.read(chatProvider(widget.chatId).notifier).getMessages(),
        builder: (context, index) => ChatBubbleWidget(
          index: index,
          inputFocus: widget.focusNode,
          previousDate: index == 0
              ? DateTime(1970)
              : widget.state.messages[index - 1].createdAt,
          data: widget.state.messages[index],
          chat: chat,
          controller: inputController,
          isLast: index == widget.state.messages.length - 1,
          isDark: themeData.isDarkMode,
          grayColor: themeData.grayTextColor,
          backgroundColor: themeData.backgroundColor,
          textScale: themeData.textScale,
        ),
      ),
    );
  }

  /// Build chat input widget for typing messages
  Widget _buildChatInput(dynamic inputController, _ChatThemeData themeData) {
    return ChatInputWidget(
      controller: inputController,
      createChat: widget.onCreateChat,
      focusNode: widget.focusNode,
      isDark: themeData.isDarkMode,
      grayColor: themeData.grayTextColor,
      backgroundColor: themeData.backgroundColor,
    );
  }
}

/// Theme data container for chat screen styling
class _ChatThemeData {
  final bool isDarkMode;
  final Color? backgroundColor;
  final Color grayTextColor;
  final Color? textColor;
  final Color buttonBackgroundColor;
  final Color arrowColor;
  final double textScale;

  const _ChatThemeData({
    required this.isDarkMode,
    required this.backgroundColor,
    required this.grayTextColor,
    required this.textColor,
    required this.buttonBackgroundColor,
    required this.arrowColor,
    required this.textScale,
  });

  /// Create theme data from chat settings configuration
  factory _ChatThemeData.fromConfig(dynamic config) {
    return _ChatThemeData(
      isDarkMode: config.isDarkMode,
      backgroundColor: config.isDarkMode ? const Color(0xFF121212) : null,
      grayTextColor: config.isDarkMode
          ? WayaColors.greyColor300
          : WayaColors.greyColor500,
      textColor: config.isDarkMode ? Colors.white : null,
      buttonBackgroundColor: config.isDarkMode
          ? WayaColors.darkGrey
          : WayaColors.greyColor200,
      arrowColor: config.isDarkMode ? Colors.white : WayaColors.black,
      textScale: config.textScale,
    );
  }
}
