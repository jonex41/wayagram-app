import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/utils/waya_utils.dart';
import 'package:wayagram/features/explore/widgets/grouped_widget_header.dart';
import 'package:wayagram/shared/paginated_data/paginated_data_view.dart';
import 'package:wayagram/features/shop/order/data/model/order_response_model.dart';
import 'package:wayagram/features/shop/order/vm/order_vm.dart';
import 'package:wayagram/features/shop/widgets/card_loading_state.dart';
import 'package:wayagram/features/shop/widgets/empty_state.dart';
import 'package:wayagram/features/shop/widgets/filter_widget.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/features/shop/order/widgets/single_order_widget.dart';

class AllOrders extends ConsumerStatefulWidget {
  const AllOrders({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AllOrdersState();
}

class _AllOrdersState extends ConsumerState<AllOrders> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {}); // Rebuild when search text changes
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //final state = ref.watch(orderVmProvider);

    return Expanded(
      child: PaginatedDataView<Order>(
        trailingWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GroupedWidgetHeader(
              isVisible: true,
              subTitle: 'View and manage your orders',
              title: 'Orders',
            ),
            const Gap(15),
            FilterWidget(
              hintText: 'Search Orders by ID, name, token, etc.',
              search: searchController,
            ),
            const Gap(15),
          ],
        ),
        emptyState: EmptyState(
          assetImage: WayaAssets.images.wallet.searchDocu.image(scale: 1.5),
          message: "No Order Yet",
        ),
        loadingState: const CardLoadingState(count: 6),
        fetchData: ref.read(orderVmProvider.notifier).getOrders,
        result: (data, s) {
          final filteredOrder = WayaUtils.search<Order>(data, [
            'id',
            'pickupAddress',
            'deliveryAddress',
            'shopName',
            'deliveryToken',
            'deliveryType',
          ], searchController.text);
          return ListView.builder(
            itemCount: filteredOrder.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return SingleOrderWidget(order: filteredOrder[index]);
            },
          );
        },
      ),
    );
  }
}
