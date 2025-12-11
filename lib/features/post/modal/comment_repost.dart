import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:svg_flutter/svg.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/controller/debug_console.dart';
import 'package:wayagram/core/data/local_data_source.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/service/notification_service.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/dto/chat.dart';
import 'package:wayagram/features/chat/model/default.dart';
import 'package:wayagram/features/chat/model/message.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/moments/data/model/moment_response_model.dart';
import 'package:wayagram/features/moments/data/repo/moment_repository.dart';
import 'package:wayagram/features/moments/vm/moment_vm.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/shared/features/profile/model/post.dart';
import 'package:wayagram/shared/features/profile/vm/post_notifier.dart';

class CommentRepost extends ConsumerStatefulWidget {
  final TextEditingController textController;
  final PostModel post;
  final PostModel? postWholeModel;

  // Construct.
  const CommentRepost({
    super.key,
    required this.textController,
    required this.post,
    this.postWholeModel,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ReplyMomentWidgetState();
}

class _ReplyMomentWidgetState extends ConsumerState<CommentRepost> {
  final TextEditingController newTextController = TextEditingController();
  Map<String, bool> likedMoments = {};
  Map<String, String> comment = {};
  bool _isMounted = false;

  @override
  void initState() {
    super.initState();
    newTextController.text = widget.postWholeModel?.content ?? "";
    _isMounted = true;
  }

  @override
  void dispose() {
    _isMounted = false;
    widget.textController.clear();
    super.dispose();
  }

  void safeUpdateComment(String value) {
    if (!_isMounted) return;

    setState(() {
      // comment.addAll({widget.moment.id: value});
    });
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    // final notifier = ref.read(replyMomentVmProvider(widget.uniqueKey).notifier);
    final conversationNotifier = ref.read(conversationProvider.notifier);
    // bool isLiked = likedMoments[widget.moment.id] ?? false;

    //? Now move forward.
    return Container(
      width: size.width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: TextField(
                //  focusNode: widget.focusNode,
                controller: newTextController,
                onTap: () {
                  //  widget.pause();
                },
                onTapOutside: (event) {
                  // widget.continues();
                },
                style: TextStyle(
                  fontSize: 14,
                  color: wayaTheme.colorScheme.greyColor600,
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2000),
                    borderSide: BorderSide(
                      width: 1,
                      color: wayaTheme.colorScheme.greyColor200,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2000),
                    borderSide: BorderSide(
                      width: 1,
                      color: wayaTheme.colorScheme.greyColor200,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2000),
                    borderSide: BorderSide(
                      width: 1,
                      color: wayaTheme.colorScheme.greyColor200,
                    ),
                  ),
                  hintText: 'Repost Comment',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: wayaTheme.colorScheme.black,
                  ),
                ),
                onChanged: (value) {
                  if (!_isMounted) return;

                  // widget.pause();
                  //  safeUpdateComment(value);
                },
              ),
            ),
          ),

          // Some space.
          SizedBox(width: 5.w),

          //? If this has any comments...
          SizedBox(
            width: 45,
            height: 45,
            child: WayaButton(
              height: 45,
              radius: 45,
              callback: () async {
                // widget.continues();

                if (newTextController.text.isEmpty) return;
                PostModel? result;
                if (widget.postWholeModel == null) {
                  result = await ref
                      .read(pageVmProvider.notifier)
                      .repostPostWithContent(
                        context,
                        widget.post,
                        newTextController.text,
                      );
                  PushNotifications.showSimpleNotification(
                    title: "Repost",
                    body: "Post has been reposted successfully.",
                    payload: "{}",
                  );
                } else {
                  result = await ref
                      .read(pageVmProvider.notifier)
                      .editRepostPostWithContent(
                        context,
                        widget.postWholeModel!,
                        newTextController.text,
                      );
                  PushNotifications.showSimpleNotification(
                    title: "Repost",
                    body: "Post has been Edited successfully.",
                    payload: "{}",
                  );
                }

                //? This is fine.
                if (result != null) {
                  WayaNav.goBack();
                  widget.textController.text = '';
                  if (context.mounted) {
                    // loadingController.value = true;
                    await ref
                        .read(pageVmProvider.notifier)
                        .sharePost(context, postId: widget.post.id);
                    ref
                        .read(userPostsProvider.notifier)
                        .getPostsForUser(widget.postWholeModel?.userId ?? "");
                  }
                }
              },
              centerWidget: Center(
                child: SvgPicture.asset(WayaAssets.icons.aMoment.path),
              ),
            ),
          ),
          //? Since there are no comments, let's try liking it shall we?
        ],
      ),
    );
  }
}

class ReplyMomentState {
  final bool isLiked;
  final bool isComment;
  final bool isLoading;
  final String comment;
  final MomentData? moment;

  ReplyMomentState({
    this.isComment = false,
    this.isLiked = false,
    this.isLoading = false,
    this.moment,
    this.comment = '',
  });

  ReplyMomentState copyWith({
    bool? isLiked,
    bool? isComment,
    MomentData? moment,
    bool? isLoading,
    String? comment,
  }) {
    return ReplyMomentState(
      isComment: isComment ?? this.isComment,
      isLiked: isLiked ?? this.isLiked,
      comment: comment ?? this.comment,
      moment: moment ?? this.moment,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final replyMomentVmProvider =
    StateNotifierProvider.family<ReplyMomentVm, ReplyMomentState, String>((
      ref,
      uniqueKey,
    ) {
      ref.watch(momentVmProvider);
      return ReplyMomentVm(
        MomentRepository.instance,
        WayaSecureDataSource(),
        ref,
      );
    });

class ReplyMomentVm extends StateNotifier<ReplyMomentState> {
  final Ref ref;
  final localStorageService = WayaLocalDataSource();
  final WayaSecureDataSource _secureDataSource;
  final MomentRepository _momentRepository;
  bool _isDisposed = false;
  ReplyMomentVm(this._momentRepository, this._secureDataSource, this.ref)
    : super(ReplyMomentState());

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void initialize() {
    state = state.copyWith(isLiked: false);
  }

  void updateComment(String comment) {
    if (_isDisposed) return;
    state = state.copyWith(comment: comment);
  }

  void isCommented(bool isComment, String id, String userId) async {
    // if (_isDisposed) return;
    state = state.copyWith(isComment: isComment);
    await postSingleUserMoment(momentId: id, userId: userId, isComment: true);
  }

  void toggleLiked(bool liked, String id, String userId) async {
    // if (_isDisposed) return;
    state = state.copyWith(isLiked: liked);

    await postSingleUserMoment(momentId: id, userId: userId, isLiked: true);
  }

  Future<void> postSingleUserMoment({
    required String momentId,
    required String userId,
    bool? isComment,
    bool? isLiked,
  }) async {
    try {
      final profileId = await _secureDataSource.getUserId();
      //print('viewing moment here');
      if (profileId == userId) return;

      final response = await _momentRepository.viewMoments(
        // profileId: profileId!,
        momentId: momentId,
        likeMoment: isLiked,
        comment: isComment,
      );

      if (!response.success) return;
      localStorageService.viewMoment(momentId);
      state = state.copyWith();
    } catch (e) {
      WayaDebugConsoleController.instance.addException(
        WayaDebugHelpers.getMessage(e),
        e,
        WayaDebugEventModule.moments,
        WayaDebugHelpers.getStackTrace(e),
      );
    }
  }
}
