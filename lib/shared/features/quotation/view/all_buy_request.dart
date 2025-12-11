import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/shared/features/quotation/vm/default.dart';
import 'package:wayagram/shared/features/quotation/widget/buy_request.dart';

class SellerBuyRequestsScreen extends _AllBuyRequestsScreen {
  static const route = '/quotation/seller/requests/all';

  //? Construct.
  const SellerBuyRequestsScreen({super.key, super.isSelf = false});
}

class BuyerBuyRequestsScreen extends _AllBuyRequestsScreen {
  static const route = '/quotation/buyer/requests/all';

  //? Construct.
  const BuyerBuyRequestsScreen({super.key, super.isSelf = true});
}

class _AllBuyRequestsScreen extends ConsumerStatefulWidget {
  final bool isSelf;

  // Construct.
  const _AllBuyRequestsScreen({super.key, required this.isSelf});

  @override
  ConsumerState<_AllBuyRequestsScreen> createState() =>
      _AllBuyRequestsScreenState();
}

class _AllBuyRequestsScreenState extends ConsumerState<_AllBuyRequestsScreen> {
  late final provider = widget.isSelf
      ? userQuotationsProvider
      : othersQuotationsProvider;
  final controller = TextEditingController();
  late final notifier = ref.read(provider.notifier);
  final handler = WayaObservableScrollController();
  bool? _originalSyncingValue;

  @override
  void initState() {
    super.initState();
    // Store the original value and set syncing state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notifier.getBuyRequests();
        _originalSyncingValue = ref.read(provider).isSyncingRequests;
        notifier.setSyncingState(true);
      }
    });
  }

  @override
  void dispose() {
    // Only restore state if we have a stored value and widget is still mounted
    if (_originalSyncingValue != null && mounted) {
      try {
        notifier.setSyncingState(_originalSyncingValue!);
      } catch (e) {
        // Silently handle if notifier is no longer available
      }
    }
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(provider);
    final request = state.filterRequests(controller.text);

    //? This is fine.
    return WayaScaffold(
      isScrollable: false,
      title: widget.isSelf ? "My Quotations" : "All Quotations",
      body: WayaPaginatedListView(
        shouldFetch: !state.isLoadingRequests,
        isAtEnd: !state.hasNextRequest,
        nextPage: state.requestPage,
        itemCount: request.length,
        handler: handler,
        getPage: (page) => notifier.getBuyRequests(),
        builder: (context, index) => QuotationBuyRequestWidget(
          index: index,
          data: request[index],
          notifier: notifier,
        ),
      ),
      // ListView.builder(
      //   shrinkWrap: true,
      //   physics: const NeverScrollableScrollPhysics(),
      //   itemCount: request.length,
      //   itemBuilder: (context, index) => QuotationBuyRequestWidget(
      //     index: index,
      //     data: request[index],
      //     notifier: notifier,
      //   ),
    );
  }
}
