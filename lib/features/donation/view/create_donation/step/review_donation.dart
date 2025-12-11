import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/waya_buttons.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/view/loading_state.dart';
import 'package:wayagram/features/donation/vm/donation_vm.dart';

class ReviewDonation extends ConsumerStatefulWidget {
  final Function(int index) goBack;
  final Function gotoPreviousTab;
  final bool isWayagramDeal;
  const ReviewDonation({
    super.key,
    required this.goBack,
    required this.gotoPreviousTab,
    this.isWayagramDeal = false,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ReviewDonationState();
}

class _ReviewDonationState extends ConsumerState<ReviewDonation> {
  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(donationProvider);
    final donation = ref.watch(donationProvider.notifier);
    print(viewModel.targetAmount);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Review Donation Details", style: wayaTheme.textTheme.titleLarge),
        const Gap(5),
        Text(
          "Review your donation details before submission",
          style: wayaTheme.textTheme.hintStyle,
        ),
        const Gap(20),
        Text(
          "Donation Thumbnail",
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.black,
          ),
        ),
        const Gap(15),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: viewModel.donationImage.isNotEmpty
              ? viewModel.donationImage[0].file != null
                    ? Image.file(
                        viewModel.donationImage[0].file!,
                        fit: BoxFit.cover,
                        height: 200,
                        width: double.infinity,
                        filterQuality: FilterQuality.high,
                        scale: 1,
                      )
                    : Image(
                        image: SafeImageUtils.safeNetworkImageProvider(
                          viewModel.donationImage[0].url,
                        ),
                        fit: BoxFit.cover,
                        height: 200,
                        width: double.infinity,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          width: double.infinity,
                          color: Theme.of(context).colorScheme.greyColor200,
                          child: Icon(
                            Icons.image_not_supported,
                            color: Theme.of(context).colorScheme.greyColor500,
                            size: 40,
                          ),
                        ),
                      )
              : SizedBox.shrink(),
        ),
        const Gap(30),
        EditHeader(
          onTap: () {
            widget.goBack(0);
          },
          title: 'Donation Information ',
        ),
        _reviewText('Cause Title', viewModel.title.capitalizeFirst),
        const Gap(10),
        _reviewText('Cause Description', viewModel.description.capitalizeFirst),
        const Gap(10),
        _reviewText('Proposed Solution', viewModel.solution.capitalizeFirst),
        const Gap(10),
        _reviewText('Impact Statement', viewModel.statement.capitalizeFirst),
        const Gap(10),
        _reviewText(
          'Target Amount',
          WayaHelpers.formatPrice(
            int.tryParse(viewModel.targetAmount.split(".").first) ?? 0,
          ),
        ),
        const Gap(10),
        Row(
          children: [
            _reviewText('Start Date', viewModel.startDate),
            Spacer(),
            _reviewText('End Date', viewModel.endDate),
          ],
        ),
        const Gap(10),
        _reviewText('Fundraiser Details', viewModel.details.capitalizeFirst),
        const Gap(10),
        _reviewText(
          'Privacy Settings',
          viewModel.privacyOption.capitalizeFirst,
        ),
        const Gap(10),
        Row(
          children: [
            _reviewText(
              'Show Amount Raised',
              viewModel.showAmountRaised ? 'Yes' : 'No',
            ),
            Spacer(),
            _reviewText(
              'Show Number of Donors',
              viewModel.showNumberOfDonors ? 'Yes' : 'No',
            ),
          ],
        ),
        const Gap(30),
        WayaButton(
          callback: !viewModel.isLoading
              ? () async {
                  await donation.onSubmit(
                    viewModel.title,
                    viewModel.description,
                    viewModel.solution,
                    viewModel.statement,
                    viewModel.targetAmount.split(".").first ?? "",
                    viewModel.minimumDonationAmount.split(".").first ?? "",
                    viewModel.privacyOption,
                    viewModel.endDate,
                    viewModel.donationImage,
                    viewModel.startDate,
                    viewModel.category,
                    viewModel.showAmountRaised,
                    context: context,
                  );
                }
              : null,
          centerWidget: LoadingState(
            loading: viewModel.isLoading,
            text: 'Post Donation',
          ),
        ),
        const Gap(8),
        WayaButton(
          text: 'Go Back',
          color: wayaTheme.colorScheme.transparent,
          textColor: wayaTheme.colorScheme.customBlack,
          border: Border.all(
            width: 1,
            color: wayaTheme.colorScheme.greyColor300,
          ),
          callback: () {
            WayaNav.goBack();
          },
        ),
      ],
    );
  }

  Widget _reviewText(String title, String? subTitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            fontFamily: WayaConstants.fontFamily,
            color: Theme.of(context).colorScheme.greyColor500,
          ),
        ),
        Text(
          subTitle ?? '',
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            fontFamily: WayaConstants.fontFamily,
            color: Theme.of(context).colorScheme.greyColor900,
          ),
        ),
      ],
    );
  }
}

class EditHeader extends StatelessWidget {
  final VoidCallback onTap;
  final String title;

  const EditHeader({super.key, required this.onTap, required this.title});

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle().wayaCopyWith(
            color: wayaTheme.colorScheme.customBlack,
            fontSize: 16.sp,
          ),
        ),
        const Gap(3),
        Expanded(
          child: Divider(
            color: wayaTheme.colorScheme.greyColor200,
            thickness: 1,
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: wayaTheme.colorScheme.greyColor300,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.edit_outlined),
                const Gap(5),
                Text(
                  "Edit",
                  style: TextStyle().wayaCopyWith(
                    color: wayaTheme.colorScheme.customBlack,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
