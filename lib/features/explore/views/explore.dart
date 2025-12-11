import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/interests/vm/select_interest_vm.dart';
import 'package:wayagram/features/bottom_view/bottom_view_vm.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/event/views/event_view.dart';
import 'package:wayagram/features/event/vm/event_vm.dart';
import 'package:wayagram/features/explore/bottom_sheet/create_sheet.dart';
import 'package:wayagram/features/explore/views/display_feed.dart';
import 'package:wayagram/features/explore/vm/explore_vm.dart';
import 'package:wayagram/features/explore/widgets/event_card.dart';
import 'package:wayagram/features/explore/widgets/explore_header.dart';
import 'package:wayagram/features/explore/widgets/explore_our_services.dart';
import 'package:wayagram/features/explore/widgets/grouped_widget_header.dart';
import 'package:wayagram/features/moments/vm/moment_vm.dart';
import 'package:wayagram/features/notifications/views/default.dart';
import 'package:wayagram/features/polls_and_voting/views/polls_and_votes.dart';
import 'package:wayagram/features/quotation/buyer/views/create_request/create_request.dart';
import 'package:wayagram/features/shop/cart/vm/cart_vm.dart';
import 'package:wayagram/shared/engagement/provider/product_engagement_monitor.dart';
import 'package:wayagram/features/shop/seller/data/model/product_response_model.dart';
import 'package:wayagram/features/shop/vm/shop_vm.dart';
import 'package:wayagram/features/shop/widgets/categories_filter_widget.dart';
import 'package:wayagram/features/shop/widgets/product_card.dart';
import 'package:wayagram/shared/features/chat/widget/conversation.dart';
import 'package:wayagram/shared/features/location/vm/waya_location_repository.dart';
import 'package:wayagram/shared/features/follow/widget/default.dart';
import 'package:wayagram/shared/features/moments/notifier/other_user_moments.dart';
import 'package:wayagram/shared/features/profile/shared_posts.dart';
import 'package:wayagram/shared/features/moments/shared_moments.dart';
import 'package:wayagram/shared/features/profile/view/donations.dart';
import 'package:wayagram/shared/features/profile/view/pages.dart';

import 'package:wayagram/shared/features/profile/view/groups.dart';
import 'package:wayagram/shared/features/profile/view/polls.dart';
import 'package:wayagram/shared/features/quotation/view/buy_request.dart';
import 'package:wayagram/shared/features/quotation/vm/default.dart';
import 'package:wayagram/shared/features/ugt/widget/ugt_contest.dart';

class Explore extends ConsumerStatefulWidget {
  const Explore({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExploreState();
}

class _ExploreState extends ConsumerState<Explore> {
  final suggestedFriendsHandler = WayaObservableScrollController();
  final quotationSearch = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeData());
  }

  Future<void> _initializeData() async {
    try {
      // Execute all data loading operations in parallel for better performance
      await Future.wait([
        // User-related data
        ref.read(selectInterestProvider.notifier).getUserInterest(),
        ref.read(conversationProvider.notifier).getBlockedUsers(),
        ref.read(cartVmProvider.notifier).loadCart(),

        // Location data
        ref.read(regionsProvider.notifier).getCurrentCountry(),

        // Shop data
        ref.read(shopVmProvider.notifier).allCategories(1),
        ref.read(shopVmProvider.notifier).getAllProducts(page: 1, limit: 20),

        // Events and feeds
        ref.read(eventVmProvider.notifier).getEventWithStatus(page: 1),
        ref.read(exploreVmProvider.notifier).getUserFeeds(),

        ref.read(momentVmProvider.notifier).getUserMoments(1),
        otherUserMoments.getAllMoments(),
        ref.read(othersQuotationsProvider.notifier).reloadQuotationsOrder(),
      ]);
    } catch (e) {
      // Handle initialization errors gracefully
      debugPrint('Error initializing explore data: $e');
    }
  }

  @override
  void dispose() {
    quotationSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final exploreState = ref.watch(exploreVmProvider);
    final state = ref.watch(shopVmProvider);
    final notifier = ref.read(shopVmProvider.notifier);
    final eventState = ref.watch(eventVmProvider);
    //load moment
    // ref.read(momentVmProvider.notifier).getUserMoments(1);
    // otherUserMoments.getAllMoments();
    // ref.read(othersQuotationsProvider.notifier).reloadQuotationsOrder();

    return WayaScaffold(
      isLoading: false,
      scrollController: BottomViewVm.exploreScrollController,
      backgroundColor: wayaTheme.colorScheme.scaffoldColor,
      appBar: AppBar(
        toolbarHeight: kToolbarHeight,
        backgroundColor: wayaTheme.colorScheme.scaffoldColor2,
        title: ExploreHeader(),
        actions: [
          Container(
            padding: const EdgeInsets.fromLTRB(0, 0, 15, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Material(
                  shape: CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: InkWell(
                      onTap: () {
                        WayaNav.toNamed(WayaNotifications.route);
                      },
                      child: WayaAssets.icons.notifications.svg(
                        height: 24,
                        width: 24,
                      ),
                    ),
                  ),
                ),
                const Gap(15),
                WayaDp(
                  onTap: () {
                    WayaNav.toNamed('/general-settings');
                  },
                  radius: 18.r,
                ),
              ],
            ),
          ),
        ],
        leading: Container(
          padding: const EdgeInsets.fromLTRB(15, 0, 0, 0),
          child: WayaAssets.images.wayalogoUnlabelled.image(),
        ),
      ),
      isScrollable: true,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(20),
          ExploreOurServices(),
          const Gap(25),
          Text("Moments", style: wayaTheme.textTheme.titleLarge),
          const Gap(15),
          SharedMoments(),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () =>
                WayaNav.removeUntilNamed(BottomView.route, arguments: 3),
            subTitle: 'Have a buy request, just create a quote',
            title: 'Get Quotation',
          ),
          const Gap(20),
          WayaButton(
            centerWidget: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.add,
                  size: 28,
                  color: wayaTheme.colorScheme.primary600,
                ),
                const Gap(8),
                Text(
                  "Create a Quote",
                  style: TextStyle().wayaCopyWith(
                    color: wayaTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
            callback: () => WayaNav.toNamed(CreateRequest.route),
            color: wayaTheme.colorScheme.primary50,
          ),
          const Gap(25),
          SharedOthersBuyRequestsWidget(
            isExpanded: false,
            controller: quotationSearch,
          ),

          //? For the next section.
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed(
                BottomView.route,
                arguments: 1,
                preventDuplicates: false,
              );
            },
            subTitle: 'Explore Categories & Best Offers',
            title: 'Shop',
          ),
          const Gap(10),
          CategoriesFilterWidget(
            setCategory: (value) {
              ref.read(shopVmProvider.notifier).setCategory(value);
              for (String categoryId in value) {
                ref
                    .read(productEngagementProvider.notifier)
                    .addCategory(categoryId, ProductPoint.searchPoint.value);
              }
            },
          ),
          const Gap(25),
          state.isLoading
              ? _buildProductLoadingState(context: context)
              : _buildProductGrid(
                  products: notifier.filteredProducts.length > 2
                      ? notifier.filteredProducts.sublist(0, 2)
                      : notifier.filteredProducts,
                ),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () => WayaNav.toNamed(DisplayFeed.route),
            subTitle:
                'Explore content based on your interests and interactions.',
            title: 'Discover',
          ),
          const Gap(25),
          SharedPosts(),
          const Gap(25),
          SharedSuggestedFriendsWidget(
            isExpanded: false,
            handler: suggestedFriendsHandler,
          ),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () => WayaNav.toNamed(
              BottomView.route,
              arguments: 2,
              preventDuplicates: false,
            ),
            subTitle: 'Support a cause that matters',
            title: 'Donations',
          ),
          const Gap(25),
          DonationsFeedWidget(),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/pages');
            },
            subTitle: 'View and manage pages',
            title: 'Pages',
          ),
          const Gap(25),
          PagesFeedWidget(isFollow: true, isManaged: true, isRecommended: true),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/groups');
            },
            subTitle: 'View and manage groups',
            title: 'Groups',
          ),
          const Gap(25),
          GroupsFeedWidget(
            isGroupIJoined: true,
            isMyGroups: true,
            isRecommended: true,
          ),
          const Gap(25),
          if (eventState.upcomingEvents.isNotEmpty) ...[
            GroupedWidgetHeader(
              onTap: () {
                WayaNav.toNamed(EventView.route);
              },
              subTitle: 'Join upcoming activities',
              title: 'Events',
            ),
            const Gap(25),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: eventState.upcomingEvents.length > 2
                  ? eventState.upcomingEvents.sublist(0, 2).length
                  : eventState.upcomingEvents.length,
              itemBuilder: (context, index) {
                return EventCard(
                  event: eventState.upcomingEvents.length > 2
                      ? eventState.upcomingEvents.sublist(0, 2)[index]
                      : eventState.upcomingEvents[index],
                  userId: exploreState.userId,
                );
              },
            ),
          ],
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed(PollAndVoting.route);
            },
            subTitle: 'Join upcoming activities',
            title: 'Polls & Voting',
          ),
          const Gap(25),

          PollsFeedWidget(isExplore: true),
          const Gap(25),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.removeUntilNamed(BottomView.route, arguments: 4);
            },
            subTitle: 'Connect with friends and communities',
            title: 'Chats & Calls',
          ),
          const Gap(25),
          const ConversationFeedWidget(isExpanded: false),

          const Gap(25),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed("/ugt-home");
            },
            subTitle: 'Join Upcoming Activities',
            title: 'Contests',
          ),
          const Gap(25),
          UgtContestWidget(isExpanded: false),
        ],
      ),
      floatingActionButton: SizedBox(
        height: 50,
        width: 50,
        child: WayaButton(
          callback: () =>
              WayaUtils.showModalSheet(context, child: CreateSheet()),
          height: 50,
          centerWidget: Center(
            child: Icon(
              Icons.add,
              color: wayaTheme.colorScheme.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid({required List<Product> products}) {
    if (products.isEmpty) return const SizedBox.shrink();

    final rowCount = (products.length / 2).ceil();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rowCount,
      itemBuilder: (context, rowIndex) {
        final firstIndex = rowIndex * 2;
        final secondIndex = firstIndex + 1;
        return Padding(
          padding: EdgeInsets.only(
            bottom: rowIndex < rowCount - 1 ? 12.0 : 0.0,
          ),
          child: Row(
            children: [
              Expanded(
                child: ProductCard(
                  product: products[firstIndex],
                  onTap: (productId) {
                    WayaNav.toNamed(
                      WayaAppRoutes.getProductDetailScreen(productId),
                    ).then((value) {
                      if (value == true) {
                        ref
                            .read(shopVmProvider.notifier)
                            .getAllProducts(page: 1, limit: 20);
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: secondIndex < products.length
                    ? ProductCard(
                        product: products[secondIndex],
                        onTap: (productId) {
                          WayaNav.toNamed(
                            WayaAppRoutes.getProductDetailScreen(productId),
                          ).then((value) {
                            if (value == true) {
                              ref
                                  .read(shopVmProvider.notifier)
                                  .getAllProducts(page: 1, limit: 20);
                            }
                          });
                        },
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductLoadingState({required BuildContext context}) {
    return Row(
      children: [
        Expanded(child: ProductCardSekeleton()),
        const Gap(12),
        Expanded(child: ProductCardSekeleton()),
      ],
    );
  }
}
