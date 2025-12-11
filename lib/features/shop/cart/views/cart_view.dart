import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/shop/cart/vm/cart_vm.dart';
import 'package:wayagram/features/shop/cart/widgets/cart_card.dart';
import 'package:wayagram/features/shop/widgets/empty_state.dart';

class CartView extends ConsumerStatefulWidget {
  static const route = '/cart';
  const CartView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CartViewState();
}

class _CartViewState extends ConsumerState<CartView> {
  bool isCartEmpty = false;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(cartVmProvider.notifier).loadCart();
    });
    super.initState();
  }

  Future<void> _confirmClearCart() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: const Text('Clear cart'),
          content: const Text(
            'Are you sure you want to remove all items from the cart?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'Clear',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
    if (shouldClear == true && mounted) {
      final notifier = ref.read(cartVmProvider.notifier);
      await notifier.clearCart(); // ensure clearCart exists on your VM
      await notifier.loadCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final restructuredCart = ref.watch(cartVmProvider);

    setState(() {
      isCartEmpty = restructuredCart.cart?.items.isEmpty ?? true;
    });

    return WayaScaffold(
      isLoading: restructuredCart.isLoading,
      isScrollable: true,
      onRefresh: () => ref.read(cartVmProvider.notifier).loadCart(),
      title: "Cart",
      appBarTrailing: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (isCartEmpty) {
                WayaUtils.showNotice(
                  context: context,
                  title: 'Cart',
                  message: 'Cart is already empty',
                  onPress: () {
                    WayaNav.goBack();
                  },
                  icon: Image.asset('assets/icons/d-code-invalid.svg'),
                  buttonText: 'OK',
                );
                return;
              }
              _confirmClearCart();
            },
            child: Text(
              "Clear Cart",
              style: wayaTheme.textTheme.bodyMedium?.copyWith(
                color: wayaTheme.colorScheme.customPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: restructuredCart.cart == null || isCartEmpty
          ? const Center(child: CartEmptyState())
          : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: restructuredCart.cart == null
                  ? 0
                  : restructuredCart.cart!.items.length,
              itemBuilder: (context, index) {
                return CartCard(
                  cartId: restructuredCart.cart!.id,
                  cartItem: restructuredCart.cart!.items[index],
                );
              },
            ),
    );
  }
}

class CartEmptyState extends StatelessWidget {
  const CartEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      buttonTrailingIcon: SvgPicture.asset('assets/icons/button-icon.svg'),
      buttontext: "Start Shopping",
      assetImage: SvgPicture.asset('assets/icons/empty-state.svg'),
      message: "No Item in the Cart",
      onTap: () => WayaNav.goBack(),
    );
  }
}
