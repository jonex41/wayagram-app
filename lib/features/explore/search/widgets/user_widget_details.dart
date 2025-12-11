import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/explore/search/model/user_detail.dart';
import 'package:wayagram/shared/features/follow/model/default.dart';
import 'package:wayagram/shared/features/follow/notifier/self.dart';
import 'package:wayagram/shared/features/follow/vm/follow_notifier.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';
import 'package:wayagram/shared/features/user/resource/user_resource.dart';
import 'package:wayagram/shared/features/user/widget/profile_picture.dart';

class FollowUserDetailsWidget extends ConsumerStatefulWidget {
  final UserDetails userDetails;
  final String userId;

  const FollowUserDetailsWidget({
    super.key,
    required this.userId,
    required this.userDetails,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _UserWidgetState();
}

class _UserWidgetState extends ConsumerState<FollowUserDetailsWidget> {
  FollowStatusModel? _followStatus;
 
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      
     
      
      final followNotifier =
          ref.read(userFollowersProvider(widget.userId).notifier);
      final followState = await followNotifier.getFollowStatus(widget.userId);
      if (mounted) {
        setState(
          () {
            _followStatus = followState;
           
          },
        );
      }
    });
  }

  Future<void> _getFollowState() async {
    if (_isLoading) return;

    _isLoading = true;
    final followNotifier =
        ref.read(userFollowersProvider(widget.userId).notifier);
    final result = await followNotifier.getFollowStatus(widget.userId);

    if (mounted) {
      setState(() {
        _followStatus = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    //? This is fine.
    return VisibilityDetector(
      key: Key('follow_user_widget_${widget.userId}'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction >= 1) {
          _getFollowState();
        }
      },
      child:Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => WayaNav.toNamed(
                    WayaAppRoutes.getProfileRoute(widget.userDetails.id??"", 'profile')),
                borderRadius: BorderRadius.circular(12.r),
                splashColor: theme.colorScheme.primary.withAlpha(30),
                focusColor:
                    const Color.fromARGB(255, 179, 173, 170).withAlpha(30),
                highlightColor: theme.colorScheme.primary.withAlpha(30),
                child: Card(
                  elevation: 0,
                  child: Container(
                    padding:
                        const EdgeInsets.only(left: 10, right: 10, bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding:
                              const EdgeInsets.only(left: 0, right: 0),
                          leading: FutureBuilder<CachedUserDataTuple?>(
                            future:    UserResource.getUserDetails(widget.userId),
                            builder: (context, asyncSnapshot) {
                              return asyncSnapshot.hasData? ChatProfilePicture(
                                user: asyncSnapshot.data?.$1,
                                radius: 20.h,
                                showActive: false,
                              ): const SizedBox();
                            }
                          ),
                          horizontalTitleGap: 5.w,
                          title: Row(
                            children: [
                              //? The fullname of the user in question.
                              Expanded(
                                child: Text(
                                 widget.userDetails.fullname,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),

                              // Infinite space.
                              SizedBox(width: 10.w),

                              //? Only show this when the user in question is not
                              //? the current user.
                              if (widget.userId != ConversationState.self.id)
                                GestureDetector(
                                  onTap: _followStatus == null
                                      ? null
                                      : () async {
                                          if (!mounted) return;
                                          
                                          //? If this user is following this one.
                                          if (_followStatus!.isUserFollowing ||
                                              _followStatus!.isRequestSent) {
                                            await myFollowProvider
                                                .unfollowUser(widget.userDetails.id??"");
                                          }

                                          //? Since I am not yet following this user...
                                          else {
                                            await myFollowProvider
                                                .followUser(widget.userDetails.id??"");
                                          }

                                          if (!mounted) return;
                                          
                                          //? Update this.
                                          await _getFollowState();
                                        },
                                  child: Container(
                                    margin: EdgeInsets.only(right: 20.w),
                                    padding: REdgeInsets.symmetric(
                                        vertical: 5.dg, horizontal: 10.dg),
                                    decoration: BoxDecoration(
                                      border: _followStatus?.isUserFollowing ==
                                              true
                                          ? Border.all(
                                              color: theme.colorScheme.primary,
                                              width: 1.5,
                                            )
                                          : null,
                                      color: _followStatus == null
                                          ? theme.colorScheme.greyColor200
                                          : _followStatus!.isUserFollowing
                                              ? theme.colorScheme.white
                                              : theme.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(7.r),
                                    ),
                                    child: Text(
                                      _followStatus == null
                                          ? "Loading"
                                          : _followStatus!.isUserFollowing
                                              ? "Unfollow"
                                              : _followStatus!.isRequestSent
                                                  ? "Cancel Request"
                                                  : "Follow",
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: _followStatus == null
                                            ? theme.colorScheme.greyColor500
                                            : _followStatus!.isUserFollowing
                                                ? theme.colorScheme.primary
                                                : theme.colorScheme.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: FutureBuilder<CachedUserDataTuple?>(
                            future:    UserResource.getUserDetails(widget.userId),
                            builder: (context, asyncSnapshot) {
                              return asyncSnapshot.hasData? Text(
                                asyncSnapshot.data?.$2.username != null
                                    ? '@${ asyncSnapshot.data?.$2.username}'
                                    : 'ID: ${ asyncSnapshot.data?.$1.id}',
                                style: theme.textTheme.bodySmall!.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.greyColor500,
                                ),
                              ):const SizedBox();
                            }
                          ),
                        ),
                        //? This is the user's bio.
                       FutureBuilder<CachedUserDataTuple?>(
                            future:    UserResource.getUserDetails(widget.userId),
                            builder: (context, asyncSnapshot) {
                              return asyncSnapshot.hasData?  Text(
                              asyncSnapshot.data?.$2.bio ?? '',
                              style: theme.textTheme.displaySmall!.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                color: theme.colorScheme.greyColor500,
                              ),
                            ):const SizedBox();
                          }
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
