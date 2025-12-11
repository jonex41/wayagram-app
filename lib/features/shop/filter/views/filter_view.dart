import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/core/utils/waya_navigation.dart';
import 'package:wayagram/features/auth/upgrade_to_business/vm/upgrade_to_business_vm.dart';
import 'package:wayagram/features/shop/filter/vm/filter_vm.dart';
import 'package:wayagram/features/shop/seller/data/model/product_response_model.dart';
import 'package:wayagram/features/shop/seller/vm/add_product_vm.dart';
import 'package:wayagram/features/shop/vm/shop_vm.dart';
import 'package:wayagram/features/shop/filter/views/product_search_result.dart';
import '../constants/filter_options.dart';
import '../widgets/filter_section.dart';
import '../widgets/price_range_input.dart';
import '../widgets/measurement_range.dart';
import '../widgets/color_filter.dart';

//********* */
// NB: This filter view is for shop use only.
//********* */

class FilterView extends ConsumerStatefulWidget {
  static const route = '/filter';
  const FilterView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _FilterViewState();
}

class _FilterViewState extends ConsumerState<FilterView> {
  List<Product> filteredProducts = [];
  List<Product> allProducts = [];
  List<Select> allStates = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final products =
            ModalRoute.of(context)!.settings.arguments as List<Product>;
        allProducts = products;
      }

      final listOfStates = await ref
          .read(upgradeToBusinessProvider.notifier)
          .fetchStates();

      if (listOfStates != null) {
        setState(() {
          allStates = listOfStates
              .map((state) => Select(label: state.label, value: state.label))
              .toList();
          applyFilter();
        });
      }
    });
    super.initState();
  }

  void applyFilter() {
    final filterState = ref.read(filterVmProvider);

    setState(() {
      if (allProducts.isEmpty) {
        filteredProducts = [];
        return;
      }

      filteredProducts = allProducts
          .where((product) => _matchesFilter(product, filterState))
          .toList();
    });
  }

  bool _matchesFilter(Product product, FilterState filterState) {
    return _matchesCategory(product, filterState) &&
        _matchesPriceRange(product, filterState) &&
        _matchesDeliveryType(product, filterState) &&
        _matchesDiscountType(product, filterState) &&
        _matchesCondition(product, filterState) &&
        _matchesState(product, filterState) &&
        _matchesDimensions(product, filterState) &&
        _matchesColor(product, filterState) &&
        _isNotWayagramDeal(product);
  }

  bool _matchesCategory(Product product, FilterState filterState) {
    return filterState.selectedCategory.isEmpty ||
        filterState.selectedCategory.contains(product.categoryId);
  }

  bool _matchesPriceRange(Product product, FilterState filterState) {
    final price = double.tryParse(product.price?.toString() ?? '0') ?? 0.0;
    final minPrice = filterState.minPrice.isEmpty
        ? 0.0
        : (double.tryParse(filterState.minPrice) ?? 0.0);
    final maxPrice = filterState.maxPrice.isEmpty
        ? double.infinity
        : (double.tryParse(filterState.maxPrice) ?? double.infinity);

    return price >= minPrice && price <= maxPrice;
  }

  bool _matchesDeliveryType(Product product, FilterState filterState) {
    return filterState.deliveryType.isEmpty ||
        filterState.deliveryType.contains(product.options);
  }

  bool _matchesDiscountType(Product product, FilterState filterState) {
    return filterState.discountType.isEmpty ||
        filterState.discountType.contains(product.discountTypeId);
  }

  bool _matchesCondition(Product product, FilterState filterState) {
    return filterState.condition.isEmpty ||
        filterState.condition.contains(product.condition);
  }

  bool _matchesState(Product product, FilterState filterState) {
    return filterState.chosenStates.isEmpty ||
        filterState.chosenStates.contains(product.state);
  }

  bool _matchesDimensions(Product product, FilterState filterState) {
    final height = product.height ?? 0;
    final width = product.width ?? 0;
    final depth = product.depth ?? 0;

    return height >= filterState.minHeight &&
        height <= filterState.maxHeight &&
        width >= filterState.minWidth &&
        width <= filterState.maxWidth &&
        depth >= filterState.minDepth &&
        depth <= filterState.maxDepth;
  }

  bool _matchesColor(Product product, dynamic filterState) {
    return filterState.colors.isEmpty ||
        (product.color != null && filterState.colors.contains(product.color));
  }

  bool _isNotWayagramDeal(Product product) {
    return product.wayagramDeal == null;
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(filterVmProvider);
    final viewModel = ref.read(filterVmProvider.notifier);
    final categories = ref.watch(shopVmProvider).categories;
    final deliveryTypes = ref.watch(addProductVmProvider).allDiscountTypes;
    final wayaTheme = Theme.of(context);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        // If the screen already popped, don't handle it
        if (didPop) return;

        // Check if the keyboard is open
        final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom != 0;

        if (isKeyboardOpen) {
          // Dismiss the keyboard instead of leaving the screen
          FocusScope.of(context).unfocus();
        } else {
          // Pop the screen normally
          Navigator.of(context).maybePop();
        }
      },
      child: WayaScaffold(
        isScrollable: true,
        resizeToAvoidBottomInset: true,
        title: "Filters",
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilterSection(
                title: 'Category',
                options: categories!,
                selectedOption: filterState.selectedCategory,
                onOptionSelected: (value) {
                  viewModel.updateCategory(value);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              PriceRangeInput(
                minPrice: filterState.minPrice,
                maxPrice: filterState.maxPrice,
                onPriceRangeChanged: (min, max) {
                  viewModel.updatePriceRange(min, max);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              FilterSection(
                title: 'Delivery Type',
                options: FilterOptions.deliveryTypes,
                selectedOption: filterState.deliveryType,
                onOptionSelected: (value) {
                  viewModel.updateDeliveryType(value);
                  applyFilter();
                },
              ),
              FilterSection(
                title: 'Condition',
                options: FilterOptions.conditions,
                selectedOption: filterState.condition,
                onOptionSelected: (value) {
                  viewModel.updateCondition(value);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              FilterSection(
                title: 'Discount Type',
                options: deliveryTypes,
                selectedOption: filterState.discountType,
                onOptionSelected: (value) {
                  viewModel.updateDiscountType(value);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              ColorFilter(
                onChanged: (colors) {
                  viewModel.updateColors(colors);
                  applyFilter();
                },
                colors: filterState.colors,
              ),
              const SizedBox(height: 24),
              MeasurementRange(
                maxValue: filterState.maxHeight,
                minValue: filterState.minHeight,
                title: 'Height',
                onChanged: (min, max) {
                  viewModel.updateHeight(min, max);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              MeasurementRange(
                maxValue: filterState.maxWidth,
                minValue: filterState.minWidth,
                title: 'Width',
                onChanged: (min, max) {
                  viewModel.updateWidth(min, max);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              MeasurementRange(
                maxValue: filterState.maxDepth,
                minValue: filterState.minDepth,
                title: 'Depth',
                onChanged: (min, max) {
                  viewModel.updateDepth(min, max);
                  applyFilter();
                },
              ),
              const SizedBox(height: 24),
              FilterSection(
                title: 'Location',
                options: allStates,
                selectedOption: filterState.chosenStates,
                onOptionSelected: (value) {
                  viewModel.updateStates(value);
                  applyFilter();
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: context.width * 0.45,
                child: WayaButton(
                  callback: () {
                    viewModel.reset();
                    applyFilter();
                  },
                  text: 'Reset',
                  color: wayaTheme.colorScheme.greyColor100,
                  textColor: wayaTheme.colorScheme.customBlack,
                ),
              ),
              SizedBox(
                width: context.width * 0.45,
                child: WayaButton(
                  callback: filteredProducts.isNotEmpty
                      ? () {
                          WayaNav.toNamed(
                            ProductSearchResult.route,
                            arguments: filteredProducts,
                          );
                        }
                      : null, // Disable if no results
                  text: 'Show ${filteredProducts.length} results',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
