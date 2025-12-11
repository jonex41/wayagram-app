import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/extensions/string_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/activity_logs/widget/activity_logs_empty_state.dart';
import 'package:wayagram/features/donation/view/application_details.dart';
import 'package:wayagram/features/donation/vm/donation_vm.dart';
import 'package:wayagram/features/donation/widget/applied_donation_widget.dart';

class SeeAllRejectedDonations extends ConsumerStatefulWidget {
  static const route = '/seeAllRejectedDonations';
  const SeeAllRejectedDonations({
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SeeAllRejectedDonationsState();
}

class _SeeAllRejectedDonationsState
    extends ConsumerState<SeeAllRejectedDonations>
    with SingleTickerProviderStateMixin {
  late TextEditingController searchController;

  void _onSearchChanged() {
    setState(() {}); // Rebuild when search text changes
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(donationProvider.notifier).getRejectedDonation();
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

    return WayaScaffold(
        resizeToAvoidBottomInset: false,
        title: "Rejected Donations",
        isLoading: viewModel.isLoading,
        isScrollable: false,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            viewModel.rejectedDonations.isEmpty
                ? ActivityLogsEmptyState(
                    text: 'You don\'t have rejected donations yet',
                  )
                : Expanded(
                    child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: viewModel.rejectedDonations.length,
                        //filteredMyDonations.length,
                        itemBuilder: (context, index) {
                          //final donation = filteredMyDonations[index];
                          final donation = viewModel.rejectedDonations[index];
                          int daysLeft =
                              DateTime.parse('${donation.expirationDate}')
                                  .difference(
                                      DateTime.parse('${donation.startDate}'))
                                  .inDays;

                          int amountRaised =
                              double.parse('${donation.amountRaised}').toInt();

                          int targetedAmount =
                              double.parse('${donation.targetAmount}').toInt();

                          double ratioLeft = amountRaised / targetedAmount;
                          return AppliedDonationWidget(
                            onTap: () async {
                              await WayaUtils.showModalSheet(context,
                                  child: ApplicationStatus(
                                    causeTitle:
                                        '${donation.title?.capitalizeFirst}',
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
                                    status: 'Rejected',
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
                                  ));
                            },
                            privacy: '${donation.privacy?.capitalizeFirst}',
                            title: '${donation.title}',
                            status: donation.status == 'pending_approval'
                                ? 'Pending'
                                : donation.status == 'approved'
                                    ? 'Accepted'
                                    : 'Rejected',
                            image: '${donation.imageURL}',
                            targetAmount: WayaHelpers.formatPrice(int.parse(
                                '${donation.targetAmount?.replaceAll('.00', '')}')),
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
                        }),
                  ),
          ],
        ));
  }
}
