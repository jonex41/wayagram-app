import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';

import 'package:wayagram/features/ugt/contest_details_view_tabs/widget/ugt_payout_history_card.dart';

import 'package:wayagram/features/ugt/widgets/ugt_empty_state.dart';
import 'package:wayagram/features/wallet/vm/wallet_vm.dart';

//"Module": "ECOMMERCE" "CONTEST" "DONATION" "POLL & VOTE" "QUOTATION" "EVENT" "COMMISSION",
class PayoutHistory extends StatefulHookConsumerWidget {
  static const route = '/payout-history-page';
  const PayoutHistory({super.key});

  @override
  ConsumerState<PayoutHistory> createState() => _ManageStateContestState();
}

class _ManageStateContestState extends ConsumerState<PayoutHistory> {
  @override
  Widget build(BuildContext context) {
    final dynamic args = ModalRoute.of(context)?.settings.arguments;
    final walletViewModel = ref.watch(walletVmProvider);
    final notifier = ref.read(walletVmProvider.notifier);

    useEffect(() {
      //? check the module type after the import
      Future.delayed(Duration.zero, () {
        notifier.fetchUserPayoutTransaction(
            args["referenceId"], args["Module"]);
      });

      return null;
    }, []);

    //? Return the WayaScaffold with the payout history
    return WayaScaffold(
      isLoading: false,
      isScrollable: true,
      title: args["Title"] ?? "Payout History",
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        //  padding: EdgeInsets.all(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //  Text("Your Bio", style: wayaTheme.textTheme.bodyMedium),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Overview", style: WayaTextStyles.bodyExtraMedium),
              ],
            ),
            const Gap(20),

            SizedBox(height: 20),

            if (walletViewModel.payoutHistoryList.isEmpty) emptyWidget(),

            if (walletViewModel.payoutHistoryList.isNotEmpty)
              ListView.builder(
                // controller: _scrollController,
                shrinkWrap: true,
                itemCount: walletViewModel.payoutHistoryList.length,
                itemBuilder: (context, index) {
                  final post = walletViewModel.payoutHistoryList[index];
                  return GestureDetector(
                    onTap: () {},
                    child: UgtPayoutHistoryCard(
                      model: post,
                      isPayout: true,
                      position: index + 1,
                    ),
                  );
                },
              ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget emptyWidget() {
    return UgtEmptyState(
        icon: WayaAssets.images.uEmptystate.image(),
        desc: "Payout history is empty",
        title: "No Payout History",
        buttonText: "Host a Contest",
        showButtonBusiness: false,
        hideButton: false,
        onTap: () {});
  }
}
