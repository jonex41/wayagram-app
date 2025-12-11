import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/features/shop/widgets/empty_state.dart';
import 'package:wayagram/shared/features/pages/notifier/page_notifier.dart';
import 'package:wayagram/shared/features/profile/widget/page.dart';

class FollowingPage extends ConsumerStatefulWidget {
  const FollowingPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _FollowingPageState();
}

class _FollowingPageState extends ConsumerState<FollowingPage>
    with SingleTickerProviderStateMixin {
  PageController pageController = PageController(
    initialPage: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(pageNotifierProvider.notifier).getPagesUserFollows();
    });
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final followedPages = ref.watch(pageNotifierProvider).followedPages;
    final isLoading = ref.watch(pageNotifierProvider).isLoading;

    if (isLoading && followedPages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return followedPages.isEmpty
        ? const PageEmptyState()
        : ListView.builder(
            padding: const EdgeInsets.only(bottom: 40),
            shrinkWrap: true,
            itemCount: followedPages.length,
            itemBuilder: (_, index) => SinglePageWidget(
              page: followedPages[index],
              index: index,
            ),
          );
  }
}

class PageEmptyState extends StatelessWidget {
  const PageEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Center(
      child: Container(
        padding: EdgeInsets.all(30),
        child: EmptyState(
            hasButton: false,
            onTap: () {},
            buttonTrailingIcon: SvgPicture.asset(
              WayaAssets.icons.addEventIcon.path,
              colorFilter: ColorFilter.mode(
                  wayaTheme.colorScheme.white, BlendMode.srcIn),
            ),
            assetImage: Image.asset(
              WayaAssets.images.emptyEvent.path,
              scale: 1.5,
            ),
            message: "You haven't followed any page yet"),
      ),
    );
  }
}
