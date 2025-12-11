import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:svg_flutter/svg.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/general_settings/profile/data/model/user_account_model.dart';
import 'package:wayagram/features/shop/order/views/all_orders.dart';
import 'package:wayagram/features/shop/buyer/views/all_products.dart';
import 'package:wayagram/features/shop/seller/views/create_shop/create_shop.dart';
import 'package:wayagram/features/shop/seller/views/create_shop/vm/create_shop_vm.dart';
import 'package:wayagram/features/shop/seller/views/seller_shop/seller_shop.dart';
import 'package:wayagram/features/shop/views/favorites_product.dart';
import 'package:wayagram/features/shop/widgets/waya_cart_icon.dart';
import 'package:gap/gap.dart';

class WayaShop extends ConsumerStatefulWidget {
  final int currentIndex;
  const WayaShop({super.key, this.currentIndex = 0});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WayaShopState();
}

class _WayaShopState extends ConsumerState<WayaShop>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  @override
  void initState() {
    _selectedIndex = widget.currentIndex;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return WayaScaffold(
      automaticallyImplyLeading: false,
      isLoading: ref.watch(createShopVmProvider).isLoading,
      isScrollable: false,
      progressIndicator: loadingState(context: context),
      onTapBackButton: () => WayaNav.toNamed(
        BottomView.route,
        arguments: 0,
        preventDuplicates: false,
      ),
      title: 'Shop',
      appBarTrailing: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 3,
        children: [
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              WayaNav.toNamed(FavoritesProducts.route);
            },
            child: Container(
              decoration: BoxDecoration(
                color: wayaTheme.colorScheme.customPrimary,
                shape: BoxShape.circle,
              ),
              padding: EdgeInsets.all(6),
              child: SvgPicture.asset(
                WayaAssets.icons.mSmallHeart.path,
                fit: BoxFit.cover,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(
                  wayaTheme.colorScheme.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          WayaCartIcon(),
        ],
      ),
      body: Column(
        children: [
          const Gap(10),
          Row(
            children: [
              WayaTabButton(
                isSelected: _selectedIndex == 0,
                text: 'All Products',
                onTap: () => setState(() => _selectedIndex = 0),
              ),
              WayaTabButton(
                isSelected: _selectedIndex == 1,
                text: 'Orders',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              if (ConversationState.self.accountType ==
                  UserAccountType.business)
                WayaTabButton(
                  isSelected: _selectedIndex == 2,
                  text: 'Manage Shops',
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
            ],
          ),
          const Gap(10),
          if (_selectedIndex == 0) AllProducts(),
          if (_selectedIndex == 1) AllOrders(),
          if (_selectedIndex == 2 &&
              ConversationState.self.accountType == UserAccountType.business)
            SellerShop(),
        ],
      ),
      floatingActionButton: Visibility(
        visible:
            ConversationState.self.accountType == UserAccountType.business &&
            _selectedIndex == 2,
        child: SizedBox(
          height: 50,
          width: 50,
          child: WayaButton(
            callback: () => WayaNav.toNamed(CreateShop.route),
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
      ),
    );
  }

  Widget loadingState({required BuildContext context}) {
    final wayaTheme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 10),
        Text(
          "Creating your shop",
          style: wayaTheme.textTheme.bodyMedium?.copyWith(
            color: wayaTheme.colorScheme.customPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
