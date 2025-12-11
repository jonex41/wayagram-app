import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/extensions/string_extension.dart';
import 'package:wayagram/core/extensions/list_filter_extension.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/activity_logs/data/model/account_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/donation_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/event_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/group_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/page_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/polls_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/ugt_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/wallet_activity_model.dart';
import 'package:wayagram/features/activity_logs/vm/activity_logs_vm.dart';
import 'package:wayagram/features/activity_logs/widget/activity_logs_empty_state.dart';
import 'package:wayagram/features/activity_logs/widget/activity_log_filter.dart';
import 'package:wayagram/features/activity_logs/widget/activity_log_search.dart';
import 'package:wayagram/features/activity_logs/widget/activity_log_list.dart';
import 'package:wayagram/shared/paginated_data/paginated_data_view.dart';

import '../state/activity_logs_state.dart';
import '../widget/activity_image_widget.dart';

class ActivityLog extends ConsumerStatefulWidget {
  static const route = '/activityLog';
  const ActivityLog({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ActivityLogState();
}

class _ActivityLogState extends ConsumerState<ActivityLog> {
  List<String> dates = [];
  late TextEditingController searchController;
  String selTransact = 'All Time';
  var lsTransact = ['All Time', 'This week', 'This month', 'This Year'];
  String title = '';

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();

    //? How we get all users from storage.

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      searchController.addListener(_onSearchChanged);
      final dynamic args = ModalRoute.of(context)?.settings.arguments;
      setState(() {
        final String name = args['name'];
        title = switch (name) {
          'shop' => 'Shop',
          'wallet' => 'Wallet',
          'account' => 'Account',
          'events' => 'Events',
          'chat' => 'Chats & Socials',
          'polls' => 'Polls and Voting',
          'pages' => 'Pages',
          'groups' => 'Groups',
          'donation' => 'Donation',
          'ugt' => 'UGT',
          _ => 'Get Quotation',
        };
      });
    });
  }

  void _onSearchChanged() {
    final value = searchController.text.trim();

    //? Leave when this has no content.
    if (value.isEmpty) return;
    setState(() {});
    // debounce(
    //   key: "search-discovery",
    //   delay: const Duration(milliseconds: 750),
    //   () {
    //     setState(() {}); // Rebuild when search text changes
    //   },
    // )();
  }

  FilterType _filterBy = FilterType.allTime;
  _searchList() {}

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(activityLogsVmProvider);
    final month = WayaDateHelper.getCurrentMonthBounds();
    final year = WayaDateHelper.getCurrentYearBounds();
    final week = WayaDateHelper.getCurrentWeekBounds();
    final height = MediaQuery.of(context).size.height;

    //? First, get the boundaries we use to filter
    final startingBound = switch (_filterBy) {
      FilterType.thisMonth => month.$1,
      FilterType.thisWeek => week.$1,
      FilterType.thisYear => year.$1,
      _ => null,
    };
    final endingBound = switch (_filterBy) {
      FilterType.thisMonth => month.$2,
      FilterType.thisWeek => week.$2,
      FilterType.thisYear => year.$2,
      _ => null,
    };

    //? Second, get the filtered data for all activity types.
    final filteredWallet =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.walletActivityDocs
        : viewModel.filterWalletDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredGroup =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.groupDocs
        : viewModel.filterGroupDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredPage =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.pageDocs
        : viewModel.filterPageDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredPolls =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.pollDocs
        : viewModel.filterPollDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredAccount =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.accountActivityDocs
        : viewModel.filterAccountDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredEvent =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.eventDocs
        : viewModel.filterEventDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredUgt =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.ugtLogDocs
        : viewModel.filterUgtDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredDonations =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.donationDocs
        : viewModel.filterDonationDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredShop =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.shopDocs
        : viewModel.filterShopDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final filteredGetQuotation =
        (startingBound == null || endingBound == null) &&
            searchController.text.trim().isEmpty
        ? viewModel.quotationDocs
        : viewModel.filterQuotationDocs(
            searchController.text.trim().isNotEmpty,
            startingBound,
            endingBound,
            searchController.text.trim(),
          );

    final dynamic args = ModalRoute.of(context)?.settings.arguments;
    final name = args['name'];
    return WayaScaffold(
      backgroundColor: WayaColors.greyColor50,
      title: "$title    ",
      isLoading: false,
      isScrollable: false,
      body: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              SizedBox(
                width: context.width - 50,
                child: Align(
                  alignment: Alignment.center,
                  child: WayaTextFormField(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),

                    prefixIcon: Icon(
                      Icons.search,
                      color: wayaTheme.colorScheme.greyColor400,
                    ),
                    controller: searchController,
                    hintText: 'Search by date',
                    maxLength: 40,
                    counterText: '',
                  ),
                ),
              ),
              const Gap(5),
              Row(
                children: [
                  const Gap(10),
                  name == "chat"
                      ? Align(
                          alignment: Alignment.bottomLeft,
                          child: ActivityLogSearch(
                            selectedTransaction: selTransact,
                            transactionOptions: lsTransact,
                            onChanged: (String? value) {
                              setState(() {
                                selTransact = value!;
                                sortList(
                                  selTransact.toLowerCase(),
                                  viewModel.socialDocs,
                                  viewModel.socialDocs1,
                                );
                              });
                            },
                          ),
                        )
                      : Align(
                          alignment: Alignment.bottomLeft,

                          child: ActivityLogFilter(
                            filterBy: _filterBy,
                            onChanged: (value) {
                              setState(() {
                                _filterBy = value!;
                              });
                            },
                          ),
                        ),
                ],
              ),
              const Gap(10),
            ],
          ),
          Expanded(
            child: _buildActivityByType(
              name,
              height,
              viewModel,
              filteredShop,
              filteredWallet,
              filteredEvent,
              filteredPolls,
              filteredAccount,
              filteredPage,
              filteredGroup,
              filteredDonations,
              filteredUgt,
              filteredGetQuotation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityByType(
    String name,
    double height,
    dynamic viewModel,
    List<EventLogDocs> filteredShop,
    List<WalletActivityDocs> filteredWallet,
    List<EventLogDocs> filteredEvent,
    List<PollsActivityDocs> filteredPolls,
    List<AccountActivityDocs> filteredAccount,
    List<PageDocs> filteredPage,
    List<GroupDocs> filteredGroup,
    List<DonationDocs> filteredDonations,
    List<UgtLogDocs> filteredUgt,
    List<EventLogDocs> filteredGetQuotation,
  ) {
    return switch (name) {
      'shop' => _buildShopActivity(height, filteredShop),
      'wallet' => _buildWalletActivity(height, filteredWallet),
      'events' => _buildEventsActivity(height, filteredEvent),
      'chat' => _buildChatActivity(height, viewModel),
      'polls' => _buildPollsActivity(height, filteredPolls),
      'account' => _buildAccountActivity(height, filteredAccount),
      'pages' => _buildPagesActivity(height, filteredPage),
      'groups' => _buildGroupsActivity(height, filteredGroup),
      'donation' => _buildDonationActivity(height, filteredDonations),
      'ugt' => _buildUgtActivity(height, filteredUgt),
      _ => _buildQuotationActivity(height, filteredGetQuotation),
    };
  }

  Widget _buildShopActivity(double height, List<EventLogDocs> filteredShop) {
    print("filtered shop length ${filteredShop.length}");
    return PaginatedDataView<EventLogDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Shop logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getShopLogs,
      result: (data, s) {
        return ActivityLogList<EventLogDocs>(
          items: filteredShop,
          getDescription: (shop) => '${shop.description}',
          getCreatedAt: (shop) => '${shop.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have shop logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildWalletActivity(
    double height,
    List<WalletActivityDocs> filteredWallet,
  ) {
    return PaginatedDataView<WalletActivityDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have wallet yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getWalletLogs,
      result: (data, s) {
        return ActivityLogList<WalletActivityDocs>(
          items: filteredWallet,
          getDescription: (wallet) =>
              '${wallet.metadata?.description ?? wallet.description}',
          getCreatedAt: (wallet) => '${wallet.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have wallet logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildEventsActivity(double height, List<EventLogDocs> filteredEvent) {
    return PaginatedDataView<EventLogDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Event logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getEventLogs,
      result: (data, s) {
        return ActivityLogList<EventLogDocs>(
          items: filteredEvent,
          getDescription: (event) => '${event.description}',
          getCreatedAt: (event) => '${event.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have event logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildChatActivity(double height, dynamic viewModel) {
    return PaginatedDataView<PageDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have chat logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getSocialLogs,
      result: (data, s) {
        for (int i = 0; i < viewModel.socialDocs.length; i++) {
          if (!dates.contains(
            viewModel.socialDocs[i].createdAt.toString().split('T')[0],
          )) {
            dates.add(
              viewModel.socialDocs[i].createdAt.toString().split('T')[0],
            );
            viewModel.socialDocs.add(viewModel.socialDocs[i]);
          }
        }
        return SingleChildScrollView(
          child: viewModel.socialDocs.isEmpty
              ? const ActivityLogsEmptyState(
                  text: 'You don\'t have Chat Logs for this week yet',
                )
              : ListView.builder(
                  padding: EdgeInsets.only(bottom: 80.h, top: 0),
                  physics: const ClampingScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: dates.length,
                  itemBuilder: (context, i) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dates[i].formatDt(),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontFamily: WayaConstants.fontFamily,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const Gap(10),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 20.h, top: 0),
                          itemCount: viewModel.socialDocs.length,
                          itemBuilder: (context, index) {
                            final searchLog = viewModel.socialDocs[index];
                            String dateTimeString = "${searchLog.createdAt}";
                            DateTime dateTime = DateTime.parse(
                              dateTimeString,
                            ).toLocal();
                            if (viewModel.socialDocs[index].createdAt
                                    .toString()
                                    .split('T')[0] ==
                                dates[i]) {
                              return ActivityImageWidget(
                                title: '${searchLog.description}',
                                subTitle:
                                    '${searchLog.createdAt.toString().formatDt2()}, '
                                    '${DateFormat.jm().format(dateTime)}',
                                image: 'assets/icons/search.svg',
                              );
                            } else {
                              return Container();
                            }
                          },
                        ),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildPollsActivity(
    double height,
    List<PollsActivityDocs> filteredPolls,
  ) {
    return PaginatedDataView<PollsActivityDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Polls logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getPollsLogs,
      result: (data, s) {
        return ActivityLogList<PollsActivityDocs>(
          items: filteredPolls,
          getDescription: (polls) => '${polls.description}',
          getCreatedAt: (polls) => '${polls.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have poll logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildAccountActivity(
    double height,
    List<AccountActivityDocs> filteredAccount,
  ) {
    return PaginatedDataView<AccountActivityDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Account logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getAccountLogs,
      result: (data, s) {
        return ActivityLogList<AccountActivityDocs>(
          items: filteredAccount,
          getDescription: (account) => '${account.description}',
          getCreatedAt: (account) => '${account.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have account logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildPagesActivity(double height, List<PageDocs> filteredPage) {
    return PaginatedDataView<PageDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Page logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getPageLogs,
      result: (data, s) {
        return ActivityLogList<PageDocs>(
          items: filteredPage,
          getDescription: (page) => '${page.description}',
          getCreatedAt: (page) => '${page.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have page logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildGroupsActivity(double height, List<GroupDocs> filteredGroup) {
    return PaginatedDataView<GroupDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Group logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getGroupLogs,
      result: (data, s) {
        return ActivityLogList<GroupDocs>(
          items: filteredGroup,
          getDescription: (group) => '${group.description}',
          getCreatedAt: (group) => '${group.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have group logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildDonationActivity(
    double height,
    List<DonationDocs> filteredDonations,
  ) {
    return PaginatedDataView<DonationDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Donation yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getDonationLogs,
      result: (data, s) {
        return ActivityLogList<DonationDocs>(
          items: filteredDonations,
          getDescription: (donation) => '${donation.description}',
          getCreatedAt: (donation) => '${donation.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have donation logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildUgtActivity(double height, List<UgtLogDocs> filteredUgt) {
    return PaginatedDataView<UgtLogDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Ugt logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getUgtLogs,
      result: (data, s) {
        print("filtered ugt length ${filteredUgt.length}");
        return ActivityLogList<UgtLogDocs>(
          items: filteredUgt,
          getDescription: (ugt) => '${ugt.description}',
          getCreatedAt: (ugt) => '${ugt.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have ugt logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  Widget _buildQuotationActivity(
    double height,
    List<EventLogDocs> filteredGetQuotation,
  ) {
    return PaginatedDataView<EventLogDocs>(
      loadingState: SizedBox(
        height: height * 0.4,
        child: const Center(child: CircularProgressIndicator()),
      ),
      emptyState: const ActivityLogsEmptyState(
        text: 'You don\'t have Quotation logs yet',
      ),
      fetchData: ref.read(activityLogsVmProvider.notifier).getQuotationLogs,
      result: (data, s) {
        return ActivityLogList<EventLogDocs>(
          items: filteredGetQuotation,
          getDescription: (quotation) => '${quotation.description}',
          getCreatedAt: (quotation) => '${quotation.createdAt}',
          formatDate: (createdAt) => createdAt.formatDt2(),
          emptyStateText:
              'You don\'t have quotation logs for ${_filterBy.name.toLowerCase()} yet',
        );
      },
    );
  }

  void sortList(String filter, List log1, List log2) {
    setState(() {
      final filtered = log2.filterByTimeRange(
        filter,
        (item) => DateTime.parse(item.createdAt.toString()),
      );
      log1.clear();
      log1.addAll(filtered);
    });
  }
}
