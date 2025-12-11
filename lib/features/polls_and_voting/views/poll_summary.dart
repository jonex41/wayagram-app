import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/extensions/string_extension.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/upgrade_to_business/views/upgrade_to_business.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/polls_and_voting/polls_bottomsheet_modal/polls_modal.dart';
import 'package:wayagram/features/polls_and_voting/vm/create_poll_vm.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';

import '../../auth/account_creation/vm/successful_setup_vm.dart';

class PollSummary extends ConsumerStatefulWidget {
  static const route = '/poll-summary';
  const PollSummary({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PollSummaryState();
}

class _PollSummaryState extends ConsumerState<PollSummary> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(createPollVotingProvider.notifier).fetchAccountType();
      // ref.read(donationVmProvider.notifier).getMyKYC();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(createPollVotingProvider);
    final wayaTheme = Theme.of(context);
    final setUp = ref.watch(successfulSetupProvider);
    String startDate = viewModel.startDate;
    String startTime = viewModel.startTimeString ?? "";
    String endDate = viewModel.endDate;
    String endTime = viewModel.endTimeString ?? '';
    DateFormat format = DateFormat("yyyy-M-d HH:mm");
    Duration daysLeft = Duration(seconds: 1);
    //print("ddd $startDate $startTime");
    //print("rr $endDate $endTime");
    try {
      DateTime parsedDate = format.parse("$startDate $startTime");
      DateTime parsedDate2 = format.parse("$endDate $endTime");
      daysLeft = parsedDate2.difference(parsedDate);
    } catch (e) {
      //  print(e);
    }
    return WayaScaffold(
      title: "Polls Summary",
      isLoading: viewModel.isLoading,
      isScrollable: true,
      appBarTrailing: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: WayaButton(
          callback: !viewModel.isLoading
              ? () async {
                  if (viewModel.pollType == 'paid' &&
                      ConversationState.self.accountType ==
                          UserAccountType.personal) {
                    //if (viewModel.pollType == 'paid' &&  viewModel.accountType  == 'PERSONAL') {

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      WayaUtils.showNotice(
                        context: context,
                        title: "You don't have a Business Account",
                        message:
                            'Please upgrade to a business account to create a paid poll',
                        onPress: () => WayaNav.toNamed(UpgradeToBusiness.route),
                        buttonText: 'Upgrade to Business',
                        secondButtonText: 'Cancel',
                        icon: Image.asset('assets/images/cp-shop.png'),
                      );
                    });
                  }
                  if (viewModel.pollType == 'paid' &&
                      ConversationState.self.accountType ==
                          UserAccountType.business) {
                    //} if(viewModel.pollType == 'paid' && viewModel.accountType  == 'BUSINESS'){
                    await ref
                        .read(createPollVotingProvider.notifier)
                        .createPoll(
                          context,
                          viewModel.pollTitle.text,
                          viewModel.startDate,
                          viewModel.endDate,
                          viewModel.startTimeString ?? "",
                          viewModel.endTimeString ?? "",
                          viewModel.voteNumber.text,
                          viewModel.pollDescription.text,
                          viewModel.firstChoiceDescription.text,
                          '${int.tryParse(viewModel.votePrice.text)}',
                          viewModel.pollType.toLowerCase(),
                          viewModel.pollDescription.text,
                        );
                    //poll.reset();
                  }
                  if (viewModel.pollType == 'free' &&
                      ConversationState.self.accountType ==
                          UserAccountType.business) {
                    //}if(viewModel.pollType == 'free' && viewModel.accountType  == 'BUSINESS'){
                    if (context.mounted) {
                      await ref
                          .read(createPollVotingProvider.notifier)
                          .createFreePoll(
                            context,
                            viewModel.pollTitle.text,
                            viewModel.startDate,
                            viewModel.endDate,
                            viewModel.startTimeString ?? "",
                            viewModel.endTimeString ?? "",
                            viewModel.voteNumber.text,
                            viewModel.pollDescription.text,
                            viewModel.firstChoiceDescription.text,
                            '${int.tryParse(viewModel.votePrice.text)}',
                            viewModel.pollType.toLowerCase(),
                            viewModel.pollDescription.text,
                          );
                    }
                    //poll.reset();
                  }
                  if (viewModel.pollType == 'free' &&
                      ConversationState.self.accountType ==
                          UserAccountType.personal) {
                    //if(viewModel.pollType == 'free' && viewModel.accountType  == 'PERSONAL'){
                    if (context.mounted) {
                      await ref
                          .read(createPollVotingProvider.notifier)
                          .createFreePoll(
                            context,
                            viewModel.pollTitle.text,
                            viewModel.startDate,
                            viewModel.endDate,
                            viewModel.startTimeString ?? "",
                            viewModel.endTimeString ?? "",
                            viewModel.voteNumber.text,
                            viewModel.pollDescription.text,
                            viewModel.firstChoiceDescription.text,
                            '${int.tryParse(viewModel.votePrice.text)}',
                            viewModel.pollType.toLowerCase(),
                            viewModel.pollDescription.text,
                          );
                    }
                    //poll.reset();
                  }
                }
              : null,
          height: 30,
          isLoading: viewModel.isLoading,
          text: 'Create',
          horizontalPadding: 12,
          textStyle: WayaTextStyles.bodySmall.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.white,
          ),
        ),
      ),
      //createPoll(context),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(10),
          Text(
            viewModel.pollTitle.text.capitalizeFirst,
            style: wayaTheme.textTheme.titleLarge,
          ),
          const Gap(5),
          Text(
            viewModel.pollDescription.text.capitalizeFirst,
            style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.greyColor500,
            ),
          ),
          const Gap(40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              summary(
                'Start Date',
                '${viewModel.startDate.formatDt()}\nat ${viewModel.startTimeString}\n',
                'Host',
                ConversationState.self.fullname ?? '',
              ),
              summary(
                'End Date',
                '${viewModel.endDate.formatDt()}\nat ${viewModel.endTimeString}\n',
                'Times to Vote',
                viewModel.voteNumber.text,
              ),
              summary(
                'Poll Type',
                '${viewModel.pollType.capitalizeFirst}\n',
                viewModel.pollType == 'free' ? '' : 'Prize per vote',
                viewModel.pollType == 'free'
                    ? ''
                    : '₦${viewModel.votePrice.text}\n',
              ),
              summary(
                'Duration',
                '${formatDuration(daysLeft)}\n',
                'Poll Status',
                viewModel.isPrivate ? "Private" : "Public",
              ),
            ],
          ),
          const Gap(40),
          Text(
            'Choices',
            style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.greyColor900,
            ),
          ),
          const Gap(10),
          SizedBox(
            height: 400,
            child: ListView.builder(
              itemCount: viewModel.choices.length,
              itemBuilder: (context, index) {
                return presImage(
                  '${viewModel.choices[index].image?.absolute.path}',
                  viewModel.choices[index].text.text.capitalizeFirst,
                  context,
                  viewModel.choices[index].image?.absolute.path == null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget summary(
    String title,
    String subTitle,
    String title2,
    String subTitle2,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.greyColor600,
          ),
        ),
        const Gap(5),
        Text(
          subTitle,
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.black,
          ),
        ),
        const Gap(15),
        Text(
          title2,
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.greyColor600,
          ),
        ),
        const Gap(5),
        Text(
          subTitle2,
          style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.black,
          ),
        ),
      ],
    );
  }

  String formatDate(String dateString) {
    // Convert "21-2-2025" to DateTime
    DateFormat inputFormat = DateFormat("d-M-yyyy");
    DateTime date = inputFormat.parse(dateString);

    // Get day, month, and year
    int day = date.day;
    String month = DateFormat("MMMM").format(date);
    String year = DateFormat("yyyy").format(date);

    // Add ordinal suffix
    String suffix = getDaySuffix(day);

    return "$day$suffix of $month $year";
  }

  // Function to get ordinal suffix (st, nd, rd, th)
  String getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return "th"; // Special case for 11-13
    switch (day % 10) {
      case 1:
        return "st";
      case 2:
        return "nd";
      case 3:
        return "rd";
      default:
        return "th";
    }
  }

  Widget presImage(String img, String? name, BuildContext ctx, bool chk) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.only(left: 20.w, bottom: 0),
      height: 60.h,
      decoration: BoxDecoration(
        border: Border.all(color: WayaColors.primary600),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: chk
                ? Container()
                : Image.file(File(img), height: 66.h, width: 50.w),
          ),
          const Gap(40),
          Text(
            name ?? '',
            style: Theme.of(ctx).textTheme.bodyMedium!.wayaCopyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w500,
              color: Theme.of(ctx).colorScheme.primary600,
            ),
          ),
        ],
      ),
    );
  }

  void confirmPoll(BuildContext context) {
    WayaUtils.showNotice(
      context: context,
      title: 'Payment Information',
      message:
          'Waya will take a commission from the payment\nand the rest of the money will be paid into your\naccount at the end of post duration or its\nexpiry date.',
      onPress: () => WayaNav.goBack(),
      icon: Image.asset('assets/images/d-code-invalid.png', height: 10),
      buttonCenterWidget: Column(
        children: [
          const Gap(8),
          InkWell(
            onTap: () {
              WayaNav.goBack();
              WayaUtils.showModalSheet(
                context,
                child: PollsModal(url: 'i am here'),
              );
            },
            child: Text(
              'Ok, I Agree',
              style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.greyColor500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String formatDuration(Duration diff) {
  int days = diff.inDays;
  int hours = diff.inHours.remainder(24);
  int minutes = diff.inMinutes.remainder(60);
  int seconds = diff.inSeconds.remainder(60);

  List<String> parts = [];

  if (days > 0) parts.add("$days day${days > 1 ? 's' : ''}");
  if (hours > 0) parts.add("$hours hour${hours > 1 ? 's' : ''}");
  if (minutes > 0) parts.add("$minutes minute${minutes > 1 ? 's' : ''}");
  if (seconds > 0) parts.add("$seconds second${seconds > 1 ? 's' : ''}");

  return parts.isEmpty ? "0 seconds" : parts.join(", ");
}
