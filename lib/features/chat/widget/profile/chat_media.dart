import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:wayagram/features/chat/model/default.dart';
import 'package:wayagram/features/chat/model/media.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/ugt/vm/ugt_post_vm.dart';
import 'package:wayagram/shared/features/chat/widget/empty_conversation.dart';
import 'package:wayagram/shared/features/media/video.dart';

import '../../../ugt/create_contest_post/video_thumbnail_ugt.dart';
import 'section_count_button.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:path/path.dart' as p;

class ChatMediaWidget extends ConsumerStatefulWidget {
  final ChatModel chat;
  final WidgetRef ref;

  // Construct.
  const ChatMediaWidget({super.key, required this.chat, required this.ref});

  @override
  ConsumerState<ChatMediaWidget> createState() => _ChatMediaWidgetState();
}

class _ChatMediaWidgetState extends ConsumerState<ChatMediaWidget> {
  final mediaTypeController = ValueNotifier(0);
  late final notifier = widget.ref.read(chatProvider(widget.chat.id).notifier);

  @override
  void initState() {
    super.initState();

    //? How.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.getChatMedia();
    });
  }

  @override
  void dispose() {
    mediaTypeController.dispose();
    super.dispose();
  }

  //? How we do this thing.
  List<ChatMediaModel> getMedia(int groupValue) {
    final state = widget.ref.read(chatProvider(widget.chat.id));
    return switch (groupValue) {
      1 => state.videos,
      2 => state.images,
      _ => state.media,
    };
  }

  @override
  Widget build(BuildContext context) {
    //? Anyways.
    final state = widget.ref.read(chatProvider(widget.chat.id));

    //? This is fine.
    return ValueListenableBuilder(
      valueListenable: mediaTypeController,
      builder: (context, groupValue, _) {
        //? Get the media you are supposed to be seeing.
        final viewedMedia = getMedia(groupValue);

        //? Return this.
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            //? Now, for the media themselves.
            Row(
              spacing: 10.w,
              children: [
                //? For all types of media..
                Expanded(
                  child: SectionCountButton(
                    title: "All Media",
                    count: state.media.length,
                    value: 0,
                    controller: mediaTypeController,
                  ),
                ),

                //? For videos
                Expanded(
                  child: SectionCountButton(
                    title: "Videos",
                    count: state.videos.length,
                    value: 1,
                    controller: mediaTypeController,
                  ),
                ),

                //? For pictures
                Expanded(
                  child: SectionCountButton(
                    title: "Images",
                    count: state.images.length,
                    value: 2,
                    controller: mediaTypeController,
                  ),
                ),
              ],
            ),

            // Some space.
            Gap(10.h),

            //? Now as it is empty.
            if (viewedMedia.isEmpty) ...[
              // Space.
              Gap(80.h),

              //? Now for the media themselves.
              EmptyConversationsWidget(
                title:
                    "No ${groupValue == 0
                        ? "media"
                        : groupValue == 1
                        ? "videos"
                        : "images"} yet",
                text: "Send the first one today",
              ),

              // Some other space.
              Gap(60.h),
            ]
            //? Since there is something to show.
            else ...[
              // Some space.
              Gap(10.h),

              //? Now for the media themselves.
              if (groupValue == 0)
                GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 5.w,
                    mainAxisSpacing: 5.h,
                  ),
                  itemCount: viewedMedia.length,
                  itemBuilder: (context, index) {
                    final media = viewedMedia[index];

                    return GestureDetector(
                      onTap: () {},

                      child: media.isImage
                          ? WayaImage(
                              imageUrl: media.media[0].mediaUrl,
                              height: 100.h,
                              width: 100.w,
                              fit: BoxFit.cover,
                            )
                          : media.isVideo
                          ? GestureDetector(
                              onTap: () {
                                WayaNav.to(
                                  transition: WayaTransition.circularReveal,
                                  WayaVideoDetailScreen(
                                    file: null,
                                    videoUrl: media.media[0].mediaUrl,
                                  ),
                                );
                              },
                              child: Container(
                                height: 100.h,
                                width: 100.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(8),
                                ),

                                child: Icon(Icons.video_camera_back_outlined),
                              ),
                            )
                          : GestureDetector(
                              onTap: () async {
                                final uri = Uri.parse(media.media[0].mediaUrl);

                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  throw 'Could not launch ${media.media[0].mediaUrl}';
                                }
                              },

                              child: Container(
                                height: 100.h,
                                width: 100.w,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(8),
                                ),

                                child: Icon(Icons.picture_as_pdf),
                              ),
                            ),
                    );
                  },
                ),

              if (groupValue == 1)
                GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 5.w,
                    mainAxisSpacing: 5.h,
                  ),
                  itemCount: viewedMedia
                      .where((post) => post.isVideo)
                      .toList()
                      .length,
                  itemBuilder: (context, index) {
                    final media = viewedMedia
                        .where((post) => post.isVideo)
                        .toList()[index];

                    return GestureDetector(
                      onTap: () {
                        WayaNav.to(
                          transition: WayaTransition.circularReveal,
                          WayaVideoDetailScreen(
                            file: null,
                            videoUrl: media.media[0].mediaUrl,
                          ),
                        );
                      },

                      child: Container(
                        height: 100.h,
                        width: 100.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),

                        child: Icon(Icons.video_camera_back_outlined),
                      ),
                    );
                  },
                ),
              if (groupValue == 2)
                GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 5.w,
                    mainAxisSpacing: 5.h,
                  ),
                  itemCount: viewedMedia
                      .where((post) => post.isImage)
                      .toList()
                      .length,
                  itemBuilder: (context, index) {
                    final media = viewedMedia
                        .where((post) => post.isImage)
                        .toList()[index];

                    return GestureDetector(
                      onTap: () {},

                      child: WayaImage(
                        imageUrl: media.media[0].mediaUrl,
                        height: 100.h,
                        width: 100.w,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
            ],
          ],
        );
      },
    );
  }
}
