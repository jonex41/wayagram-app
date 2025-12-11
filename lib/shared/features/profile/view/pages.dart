import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';
import 'package:wayagram/shared/features/pages/notifier/page_notifier.dart';
import 'package:wayagram/shared/features/profile/model/pages.dart';
import 'package:wayagram/shared/features/profile/widget/page.dart';

class PagesFeedWidget extends ConsumerStatefulWidget {
  final bool isExpanded;
  final bool isFollow;
  final bool isRecommended;
  final bool isManaged;
  const PagesFeedWidget({
    super.key,
    this.isExpanded = false,
    this.isFollow = false,
    this.isManaged = false,
    this.isRecommended = false,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PagesFeedWidgetState();
}

class _PagesFeedWidgetState extends ConsumerState<PagesFeedWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(pageNotifierProvider.notifier).getPagesUserFollows();
      ref.read(pageVmProvider.notifier).getRecommendedPages();
      ref.read(pageNotifierProvider.notifier).getCreatedPages();
    });
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final state = ref.watch(pageVmProvider);

    // Watch the page data using the new Riverpod providers
    final allFollowedPages = ref.watch(pageNotifierProvider).followedPages;
    final allCreatedPages = ref.watch(pageNotifierProvider).createdPages;
    final isLoading = ref.watch(pageNotifierProvider).isLoading;

    // followed pages
    List<PageModel> followedPages = widget.isExpanded
        ? allFollowedPages
        : allFollowedPages.sublist(0, min(allFollowedPages.length, 2));

    // recommended groups
    List<PageModel>? recommendedPages = widget.isExpanded
        ? state.recommendedPages
        : state.recommendedPages
            ?.sublist(0, min(state.recommendedPages?.length ?? 0, 2));

    // my groups
    List<PageModel> myPages = widget.isExpanded
        ? allCreatedPages
        : allCreatedPages.sublist(0, min(allCreatedPages.length, 2));

    // Show loading indicator if data is loading
    if (isLoading && allFollowedPages.isEmpty && allCreatedPages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    //? Now return the component.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.isManaged && myPages.isNotEmpty) ...[
          Text(
            "My Pages",
            style: widget.isExpanded
                ? wayaTheme.textTheme.descriptionStyle
                : wayaTheme.textTheme.bodyMedium,
          ),
          const Gap(10),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: myPages.length,
            itemBuilder: (context, index) => SinglePageWidget(
              page: myPages[index],
              index: index,
            ),
          ),
        ],
        if (widget.isFollow && followedPages.isNotEmpty) ...[
          Text(
            "Pages you follow",
            style: widget.isExpanded
                ? wayaTheme.textTheme.descriptionStyle
                : wayaTheme.textTheme.bodyMedium,
          ),
          const Gap(10),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: followedPages.length,
            itemBuilder: (context, index) => SinglePageWidget(
              page: followedPages[index],
              index: index,
            ),
          ),
        ],
        if (widget.isRecommended &&
            (recommendedPages?.isNotEmpty ?? false)) ...[
          Text(
            "Recommended for you",
            style: widget.isExpanded
                ? wayaTheme.textTheme.descriptionStyle
                : wayaTheme.textTheme.bodyMedium,
          ),
          const Gap(10),
          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: recommendedPages!.length,
            itemBuilder: (context, index) => SinglePageWidget(
              page: recommendedPages[index],
              index: index,
            ),
          ),
        ],
      ],
    );
  }
}
