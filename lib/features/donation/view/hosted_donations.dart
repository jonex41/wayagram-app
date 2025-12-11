import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/extensions/string_extension.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/activity_logs/widget/activity_logs_empty_state.dart';
import 'package:wayagram/features/auth/upgrade_to_business/views/upgrade_to_business.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/donation/view/application_details.dart';
import 'package:wayagram/features/donation/view/donation_details.dart';
import 'package:wayagram/features/donation/vm/donation_vm.dart';
import 'package:wayagram/features/donation/widget/applied_donation_widget.dart';
import 'package:wayagram/features/donation/widget/manage_donation_widget.dart';
import 'package:wayagram/features/shop/widgets/filter_widget.dart';

import '../../../shared/features/user/models/user_details_model.dart';
import 'dart:io' show Platform;

import '../../explore/widgets/grouped_widget_header.dart';

class HostedDonations extends ConsumerStatefulWidget {
  final bool isExpanded;
  const HostedDonations({super.key, this.isExpanded = false});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _HostedDonationsState();
}

class _HostedDonationsState extends ConsumerState<HostedDonations> {
  late TextEditingController searchController;

  void _onSearchChanged() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(donationProvider.notifier).getApprovedDonation();
      ref.read(donationProvider.notifier).getAppliedDonation();
      ref.read(donationProvider.notifier).getRejectedDonation();
      ref.read(donationProvider.notifier).getPendingDonation();
      ref.read(donationProvider.notifier).getMyDonation();
      ref.read(donationProvider.notifier).getMyLiveDonation();
      ref.read(donationProvider.notifier).getClosedDonation();
      ref.read(donationProvider.notifier).getMyKYC();
    });
    searchController = TextEditingController();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(donationProvider);
    final wayaTheme = Theme.of(context);
    return SizedBox(
      height: context.height * 0.56,
      child: ListView(
        children: [
          WayaButton(
            centerWidget: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/donation.svg',
                  colorFilter: ColorFilter.mode(
                    wayaTheme.colorScheme.primary300,
                    BlendMode.srcIn,
                  ),
                ),
                const Gap(10),
                Text(
                  "Create a Donation Post",
                  style: TextStyle().wayaCopyWith(
                    color: wayaTheme.colorScheme.customPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
            callback: () async {
              await ref.read(donationProvider.notifier).getMyKYC();
              if (ConversationState.self.accountType ==
                  UserAccountType.personal) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  WayaUtils.showNotice(
                    context: context,
                    title: "You don't have a Business Account",
                    message:
                        'Please upgrade to a business account to create a donation post',
                    onPress: () {
                      WayaNav.goBack();
                      WayaNav.toNamed(UpgradeToBusiness.route);
                    },
                    buttonText: 'Upgrade to Business',
                    secondButtonText: 'Cancel',
                    icon: Image.asset('assets/images/cp-shop.png'),
                  );
                });
                return;
              }
              if (viewModel.kycStatus != 'APPROVED' && context.mounted) {
                WayaUtils.showNotice(
                  context: context,
                  title: "Update KYC Information ",
                  message:
                      'You must complete KYC verification before creating a donation post',
                  onPress: () {
                    WayaNav.goBack();
                    WayaNav.toNamed(
                      '/kycUpdate',
                      arguments: {'kyc': '${viewModel.kycStatus}'},
                    );
                  },
                  buttonText: 'Update KYC',
                  secondButtonText: 'Cancel',
                  icon: Image.asset('assets/images/cp-shop.png'),
                );
              } else {
                WayaNav.toNamed('/createDonation');
              }
            },
            color: wayaTheme.colorScheme.primary50,
            isLoading: viewModel.isLoading,
          ),
          const Gap(20),
          FilterWidget(
            search: TextEditingController(),
            hintText: 'Search Donations',
          ),
          const Gap(20),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/seeAllLiveDonations');
            },
            subTitle: 'See and manage all your live donations',
            title: 'Live Donations',
          ),
          const Gap(10),
          viewModel.myLiveDonationDocs.isEmpty
              ? ActivityLogsEmptyState(
                  text: 'You don\'t have live donations yet',
                )
              : SizedBox(
                  height: Platform.isAndroid ? 350 : 250,
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: viewModel.myLiveDonationDocs.length,
                    itemBuilder: (context, index) {
                      final donation = viewModel.myLiveDonationDocs[index];
                      int daysLeft =
                          DateTime.parse('${donation.expirationDate}')
                              .difference(
                                DateTime.parse('${donation.startDate}'),
                              )
                              .inDays;
                      int amountRaised = double.parse(
                        donation.amountRaised!,
                      ).toInt();

                      int targetedAmount = double.parse(
                        donation.targetAmount!,
                      ).toInt();

                      double ratioLeft = amountRaised / targetedAmount;

                      return ManageDonationWidget(
                        text: "Manage",
                        amountRaised: donation.showRaised == false
                            ? WayaHelpers.formatPrice(
                                int.parse(
                                  '${donation.amountRaised?.replaceAll('.00', '')}',
                                ),
                              )
                            : '****',
                        targetAmount: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation.targetAmount?.replaceAll('.00', '')}',
                          ),
                        ),
                        title: donation.title?.capitalizeFirst,
                        image: donation.imageURL,
                        dayLeft: daysLeft < 0 ? '0' : '$daysLeft',
                        donationCount: donation.donationCount,
                        rangeRatio: ratioLeft,
                        onTap: () {
                          print('my clicking 4 ${donation.id}');
                          WayaNav.toNamed(
                            DonationDetails.route,
                            arguments: {
                              'id': '${donation.id}',
                              // 'title': '${donation.title?.capitalizeFirst}',
                              // 'image': '${donation.imageURL}',
                              // 'amountRaised':
                              //     '${donation.amountRaised?.replaceAll('.00', '')}',
                              // 'targetAmount':
                              //     '${donation.targetAmount?.replaceAll('.00', '')}',
                              // 'desc': '${donation.description}',
                              // 'solution': '${donation.solution}',
                              // 'impact': '${donation.impact}',
                              // 'url': '${donation.url}',
                              // 'minimumDonationAmount':
                              //     '${donation.minimumDonationAmount}',
                              // 'daysLeft': '$daysLeft',
                              // 'privacy': '${donation.privacy}',
                              // 'id': '${donation.id}',
                              // 'donationCount': '${donation.donationCount}',
                              // 'ratioLeft': ratioLeft,
                              // 'organizerId': donation.organizerId,
                              // "donation": donation,
                            },
                          );
                        },
                        buttonWidth: 60.0,
                      );
                    },
                  ),
                ),
          const Gap(20),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/seeAllApprovedDonations');
            },
            subTitle: 'See and manage all your approved donations',
            title: 'Approved Donations',
          ),
          const Gap(10),
          viewModel.approvedDonations!.isEmpty
              ? ActivityLogsEmptyState(
                  text: 'You don\'t have approved donations yet',
                )
              : SizedBox(
                  height: Platform.isAndroid ? 350 : 250,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    shrinkWrap: true,
                    itemCount: viewModel.approvedDonations?.length,
                    itemBuilder: (context, index) {
                      //final donation = filteredMyDonations[index];
                      final donation = viewModel.approvedDonations?[index];
                      int daysLeft =
                          DateTime.parse('${donation?.expirationDate}')
                              .difference(
                                DateTime.parse('${donation?.startDate}'),
                              )
                              .inDays;

                      int amountRaised = double.parse(
                        '${donation?.amountRaised}',
                      ).toInt();

                      int targetedAmount = double.parse(
                        '${donation?.targetAmount}',
                      ).toInt();

                      double ratioLeft = amountRaised / targetedAmount;
                      return ManageDonationWidget(
                        text: "Manage",
                        amountRaised: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation?.amountRaised?.replaceAll('.00', '')}',
                          ),
                        ),
                        targetAmount: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation?.targetAmount?.replaceAll('.00', '')}',
                          ),
                        ),
                        title: donation?.title?.capitalizeFirst,
                        image: donation?.imageURL,
                        dayLeft: daysLeft < 0 ? '0' : '$daysLeft',
                        donationCount: donation?.donationCount!,
                        rangeRatio: ratioLeft,
                        onTap: () {
                          WayaNav.toNamed(
                            '/donationDashboard',
                            arguments: {
                              'title': '${donation?.title?.capitalizeFirst}',
                              'image': '${donation?.imageURL}',
                              'amountRaised':
                                  '${donation?.amountRaised?.replaceAll('.00', '')}',
                              'targetAmount':
                                  '${donation?.targetAmount?.replaceAll('.00', '')}',
                              'desc': '${donation?.description}',
                              'solution': '${donation?.solution}',
                              'impact': '${donation?.impact}',
                              'url': '${donation?.url}',
                              'minimumDonationAmount':
                                  '${donation?.minimumDonationAmount}',
                              'daysLeft': '$daysLeft',
                              'id': '${donation?.id}',
                              'range': ratioLeft,
                              'donationCount': '${donation?.donationCount}',
                            },
                          );
                        },
                        buttonWidth: 120.0,
                      );
                    },
                  ),
                ),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/seeAllClosedDonations');
            },
            subTitle: 'See and manage all your closed donations',
            title: 'Closed Donations',
          ),
          const Gap(10),
          viewModel.closedDonations.isEmpty
              ? ActivityLogsEmptyState(
                  text: 'You don\'t have closed donations yet',
                )
              : SizedBox(
                  height: Platform.isAndroid ? 350 : 250,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    shrinkWrap: true,
                    itemCount: viewModel.closedDonations.length,
                    itemBuilder: (context, index) {
                      final donation = viewModel.closedDonations[index];
                      int daysLeft = DateTime.parse('${donation.createdAt}')
                          .difference(DateTime.parse('${donation.startDate}'))
                          .inDays;

                      int amountRaised = double.parse(
                        '${donation.amountRaised}',
                      ).toInt();

                      int targetedAmount = double.parse(
                        '${donation.targetAmount}',
                      ).toInt();

                      double ratioLeft = amountRaised / targetedAmount;
                      return ManageDonationWidget(
                        text: "Manage",
                        amountRaised: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation.amountRaised?.replaceAll('.00', '')}',
                          ),
                        ),
                        targetAmount: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation.targetAmount?.replaceAll('.00', '')}',
                          ),
                        ),
                        title: donation.title?.capitalizeFirst,
                        image: donation.imageURL,
                        dayLeft: daysLeft < 0 ? '0' : '$daysLeft',
                        donationCount: donation.donationCount!,
                        rangeRatio: ratioLeft,
                        onTap: () {
                          WayaNav.toNamed(
                            '/donationDashboard',
                            arguments: {
                              'title': '${donation.title?.capitalizeFirst}',
                              'image': '${donation.imageURL}',
                              'amountRaised':
                                  '${donation.amountRaised?.replaceAll('.00', '')}',
                              'targetAmount':
                                  '${donation.targetAmount?.replaceAll('.00', '')}',
                              'desc': '${donation.description}',
                              'solution': '${donation.solution}',
                              'impact': '${donation.impact}',
                              'url': '${donation.url}',
                              'minimumDonationAmount':
                                  '${donation.minimumDonationAmount}',
                              'daysLeft': '$daysLeft',
                              'id': '${donation.id}',
                              'range': ratioLeft,
                              'donationCount': '${donation.donationCount}',
                            },
                          );
                        },
                        buttonWidth: 97.w,
                      );
                    },
                  ),
                ),
          const Gap(10),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/seeAllPendingDonations');
            },
            subTitle: 'See and manage all your pending donations',
            title: 'Pending Donations',
          ),
          const Gap(10),
          viewModel.pendingDonations.isEmpty
              ? ActivityLogsEmptyState(
                  text: 'You don\'t have pending donations yet',
                )
              : SizedBox(
                  height: Platform.isAndroid ? 300 : 460,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: viewModel.pendingDonations.length,
                    itemBuilder: (context, index) {
                      final donation = viewModel.pendingDonations[index];
                      //filteredMyDonations[index];
                      int daysLeft =
                          DateTime.parse('${donation.expirationDate}')
                              .difference(
                                DateTime.parse('${donation.startDate}'),
                              )
                              .inDays;

                      int amountRaised = double.parse(
                        '${donation.amountRaised}',
                      ).toInt();

                      int targetedAmount = double.parse(
                        '${donation.targetAmount}',
                      ).toInt();

                      double ratioLeft = amountRaised / targetedAmount;
                      return AppliedDonationWidget(
                        onTap: () async {
                          await WayaUtils.showModalSheet(
                            context,
                            child: ApplicationStatus(
                              causeTitle: '${donation.title?.capitalizeFirst}',
                              solution: '${donation.solution}',
                              desc: '${donation.description}',
                              startDate: donation.startDate
                                  .toString()
                                  .formatDonationDate(),
                              endDate:
                                  '${donation.expirationDate?.formatDonationDate()}',
                              targetAmount:
                                  '${donation.targetAmount?.replaceAll('.00', '')}',
                              amountRaised:
                                  '${donation.amountRaised?.replaceAll('.00', '')}',
                              status: donation.status == 'pending_approval'
                                  ? 'Pending'
                                  : donation.status == 'approved'
                                  ? 'Accepted'
                                  : 'Rejected',
                              privacy: '${donation.privacy}',
                              showRaised: donation.showRaised == true
                                  ? 'YES'
                                  : 'NO',
                              url: '${donation.url}',
                              image: '${donation.imageURL}',
                              id: '${donation.id}',
                              donationCount: donation.donationCount,
                              daysLeft: daysLeft,
                              impact: '${donation.impact}',
                              minimumDonationAmount:
                                  '${donation.minimumDonationAmount}',
                              ratioLeft: ratioLeft,
                            ),
                          );
                        },
                        privacy: '${donation.privacy?.capitalizeFirst}',
                        title: '${donation.title}',
                        status: donation.status == 'pending_approval'
                            ? 'Pending'
                            : donation.status == 'approved'
                            ? 'Accepted'
                            : 'Rejected',
                        image: '${donation.imageURL}',
                        targetAmount: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation.targetAmount?.replaceAll('.00', '')}',
                          ),
                        ),
                        startDate: donation.startDate.toString().formatDt1(),
                        endDate: '${donation.expirationDate?.formatDt1()}',
                        color: donation.status == 'pending_approval'
                            ? WayaColors.pendingColor
                            : donation.status == 'approved'
                            ? WayaColors.success50
                            : WayaColors.error50,
                        textColor: donation.status == 'pending_approval'
                            ? WayaColors.pendingColor2
                            : donation.status == 'approved'
                            ? WayaColors.success
                            : WayaColors.error,
                      );
                    },
                  ),
                ),
          const Gap(30),
          GroupedWidgetHeader(
            onTap: () {
              WayaNav.toNamed('/seeAllRejectedDonations');
            },
            subTitle: 'See and manage all your rejected donations',
            title: 'Rejected Donations',
          ),
          const Gap(10),
          viewModel.rejectedDonations.isEmpty
              ? ActivityLogsEmptyState(
                  text: 'You don\'t have rejected donations yet',
                )
              : SizedBox(
                  height: Platform.isAndroid ? 300 : 460,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: viewModel.rejectedDonations.length,
                    itemBuilder: (context, index) {
                      final donation = viewModel.rejectedDonations[index];
                      int daysLeft =
                          DateTime.parse('${donation.expirationDate}')
                              .difference(
                                DateTime.parse('${donation.startDate}'),
                              )
                              .inDays;

                      int amountRaised = double.parse(
                        '${donation.amountRaised}',
                      ).toInt();

                      int targetedAmount = double.parse(
                        '${donation.targetAmount}',
                      ).toInt();

                      double ratioLeft = amountRaised / targetedAmount;
                      return AppliedDonationWidget(
                        onTap: () async {
                          await WayaUtils.showModalSheet(
                            context,
                            child: ApplicationStatus(
                              causeTitle: '${donation.title?.capitalizeFirst}',
                              solution: '${donation.solution}',
                              desc: '${donation.description}',
                              startDate:
                                  '${donation.startDate?.formatDonationDate()}',
                              endDate:
                                  '${donation.expirationDate?.formatDonationDate()}',
                              targetAmount:
                                  '${donation.targetAmount?.replaceAll('.00', '')}',
                              amountRaised:
                                  '${donation.amountRaised?.replaceAll('.00', '')}',
                              status: donation.status == 'pending_approval'
                                  ? 'Pending'
                                  : donation.status == 'approved'
                                  ? 'Accepted'
                                  : 'Rejected',
                              privacy: '${donation.privacy}',
                              showRaised: donation.showRaised == true
                                  ? 'YES'
                                  : 'NO',
                              url: '${donation.url}',
                              image: '${donation.imageURL}',
                              id: '${donation.id}',
                              donationCount: donation.donationCount,
                              daysLeft: daysLeft,
                              impact: '${donation.impact}',
                              minimumDonationAmount:
                                  '${donation.minimumDonationAmount}',
                              ratioLeft: ratioLeft,
                            ),
                          );
                        },
                        privacy: '${donation.privacy?.capitalizeFirst}',
                        title: '${donation.title}',
                        status: donation.status == 'pending_approval'
                            ? 'Pending'
                            : donation.status == 'approved'
                            ? 'Accepted'
                            : 'Rejected',
                        image: '${donation.imageURL}',
                        targetAmount: WayaHelpers.formatPrice(
                          int.parse(
                            '${donation.targetAmount?.replaceAll('.00', '')}',
                          ),
                        ),
                        startDate: '${donation.startDate?.formatDt1()}',
                        endDate: '${donation.expirationDate?.formatDt1()}',
                        color: donation.status == 'pending_approval'
                            ? WayaColors.pendingColor
                            : donation.status == 'approved'
                            ? WayaColors.success50
                            : WayaColors.error50,
                        textColor: donation.status == 'pending_approval'
                            ? WayaColors.pendingColor2
                            : donation.status == 'approved'
                            ? WayaColors.success
                            : WayaColors.error,
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
