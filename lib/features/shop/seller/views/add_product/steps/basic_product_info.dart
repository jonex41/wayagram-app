import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/features/shop/filter/constants/filter_options.dart';
import 'package:wayagram/features/shop/seller/data/model/add_product_state.dart';
import 'package:wayagram/features/shop/seller/vm/add_product_vm.dart';
import 'package:wayagram/features/shop/vm/shop_vm.dart';

class BasicProductInfo extends StatefulHookConsumerWidget {
  final Function gotoNextTab;
  const BasicProductInfo({super.key, required this.gotoNextTab});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _BasicProductInfoState();
}

class _BasicProductInfoState extends ConsumerState<BasicProductInfo> {
  final _formKey = GlobalKey<FormState>();

  // TextEditingControllers map for easier management
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, Function(String)> _updateMethods;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupUpdateMethods();
    _addListeners();
  }

  void _initializeControllers() {
    final currentState = ref.read(addProductVmProvider);

    _controllers = {
      'productName': TextEditingController(text: currentState.productName),
      'productQuantity': TextEditingController(
        text: currentState.productQuantity,
      ),
      'productDescription': TextEditingController(
        text: currentState.productDescription,
      ),
      'materialType': TextEditingController(text: currentState.materialType),
      'productWidth': TextEditingController(text: currentState.productWidth),
      'productHeight': TextEditingController(text: currentState.productHeight),
      'productDepth': TextEditingController(text: currentState.productDepth),
    };
  }

  void _setupUpdateMethods() {
    final notifier = ref.read(addProductVmProvider.notifier);
    _updateMethods = {
      'productName': notifier.updateProductName,
      'productDescription': notifier.updateProductDescription,
      'productQuantity': notifier.updateProductQuantity,
      'materialType': notifier.updateMaterialType,
      'productWidth': notifier.updateProductWidth,
      'productHeight': notifier.updateProductHeight,
      'productDepth': notifier.updateProductDepth,
    };
  }

  void _addListeners() {
    _controllers.forEach((key, controller) {
      controller.addListener(() => _updateMethods[key]!(controller.text));
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Getter methods for easy access
  TextEditingController get productNameController =>
      _controllers['productName']!;
  TextEditingController get productQuantityController =>
      _controllers['productQuantity']!;
  TextEditingController get productDescriptionController =>
      _controllers['productDescription']!;
  TextEditingController get materialTypeController =>
      _controllers['materialType']!;
  TextEditingController get productWidthController =>
      _controllers['productWidth']!;
  TextEditingController get productHeightController =>
      _controllers['productHeight']!;
  TextEditingController get productDepthController =>
      _controllers['productDepth']!;

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(addProductVmProvider);
    final wayaTheme = Theme.of(context);

    useEffect(() {
      // Sync controllers with ViewModel state
      // productNameController.text = viewModel.productName;
      productQuantityController.text = viewModel.productQuantity.trim().isEmpty
          ? '0'
          : viewModel.productQuantity;
      productDescriptionController.text = viewModel.productDescription;
      materialTypeController.text = viewModel.materialType;
      productDepthController.text = viewModel.productDepth;
      productHeightController.text = viewModel.productHeight;
      productWidthController.text = viewModel.productWidth;
      productNameController.text = viewModel.productName;
      productQuantityController.text = viewModel.productQuantity;

      return null;
    }, []);
    //  print("name ${viewModel.productName}");

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(wayaTheme),
        const Gap(30),
        Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextFormField(
                controller: productNameController,
                label: 'Product Name',
                hintText: 'Enter Product Name',
                validator: () => productNameController.text.isEmpty
                    ? 'Name is required'
                    : null,
                wayaTheme: wayaTheme,
              ),
              const Gap(10),

              _buildTextFormField(
                controller: productDescriptionController,
                label: 'Product Description',
                keyboardType: TextInputType.multiline,
                hintText: 'Enter Product Description',
                validator: () => productDescriptionController.text.isEmpty
                    ? 'Description is required'
                    : null,
                wayaTheme: wayaTheme,
                line: 6,
                padding: const EdgeInsets.all(12),
              ),

              const Gap(10),
              _buildTextFormField(
                controller: productQuantityController,
                label: 'Product Quantity',
                keyboardType: TextInputType.number,
                hintText: 'Enter Product Quantity',
                validator: () => productQuantityController.text.isEmpty
                    ? 'Quantity is required'
                    : null,
                wayaTheme: wayaTheme,
              ),
              const Gap(10),
              _buildTextFormField(
                controller: materialTypeController,
                label: 'Material Type (Optional)',
                hintText: 'Enter Material Type',
                validator: () => null,
                wayaTheme: wayaTheme,
              ),
              const Gap(10),
              _buildCategoryField(viewModel, wayaTheme),
              const Gap(10),
              _buildConditionField(viewModel, wayaTheme),
              const Gap(10),
              _buildColorField(viewModel),
              const Gap(20),
              _buildMeasurementToggle(viewModel, wayaTheme),
              const Gap(20),
              if (viewModel.includeMeasurement)
                _buildMeasurementFields(wayaTheme),
              const Gap(20),
              WayaButton(
                text: 'Setup Pricing and Delivery',
                callback: () => widget.gotoNextTab(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(ThemeData wayaTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Basic Product Information",
          style: wayaTheme.textTheme.titleLarge,
        ),
        const Gap(5),
        Text(
          "Start by selecting the basic details about your product",
          style: wayaTheme.textTheme.hintStyle,
        ),
      ],
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required String? Function() validator,
    required ThemeData wayaTheme,
    int? line,
    EdgeInsets? padding,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return FormField<String>(
      validator: (value) => validator(),
      builder: (formState) {
        final hasError = formState.hasError && controller.text.isEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WayaTextFormField(
              keyboardType: keyboardType,
              controller: controller,
              hintText: hintText,
              label: label,
              line: line,
              padding: padding,
              borderColor: hasError ? wayaTheme.colorScheme.error : null,
            ),
            if (hasError) _buildErrorText(formState.errorText!, wayaTheme),
          ],
        );
      },
    );
  }

  Widget _buildErrorText(String errorText, ThemeData wayaTheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text(
        errorText,
        style: TextStyle(color: wayaTheme.colorScheme.error, fontSize: 12.sp),
      ),
    );
  }

  Widget _buildCategoryField(AddProductState viewModel, ThemeData wayaTheme) {
    return FormField<String>(
      validator: (value) =>
          viewModel.productCategory.isEmpty ? 'Category is required' : null,
      builder: (formState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WayaPaginatedSelectField(
              height: 0.3,
              uniqueKey: "product-category",
              displayText: viewModel.selectedCategory,
              fetchData: ref.watch(shopVmProvider.notifier).allCategories,
              label: "Product Category",
              hintText: 'Select Product Category',
              onSelected: (value) => ref
                  .read(addProductVmProvider.notifier)
                  .update(value, "productCategory"),
            ),
            if (formState.hasError && viewModel.productCategory.isEmpty)
              _buildErrorText(formState.errorText!, wayaTheme),
          ],
        );
      },
    );
  }

  Widget _buildConditionField(AddProductState viewModel, ThemeData wayaTheme) {
    return FormField<String>(
      validator: (value) => viewModel.productCondition.isEmpty
          ? 'Product Condition is required'
          : null,
      builder: (formState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WayaSelectField<String>(
              height: 0.3,
              uniqueKey: 'product-condition',
              label: "Product Condition",
              value: viewModel.productCondition,
              hintText: 'Select Product Condition',
              items: ref.read(addProductVmProvider.notifier).conditions,
              onSelected: (value) => ref
                  .read(addProductVmProvider.notifier)
                  .update(value.first, "productCondition"),
            ),
            if (formState.hasError && viewModel.productCondition.isEmpty)
              _buildErrorText(formState.errorText!, wayaTheme),
          ],
        );
      },
    );
  }

  Widget _buildColorField(AddProductState viewModel) {
    return FormField<String>(
      validator: (value) => null,
      builder: (formState) {
        return WayaSelectField<List<Select>>(
          height: 0.3,
          uniqueKey: Uuid().v4(),
          label: "Product Color (Optional)",
          value: viewModel.productColor,
          hintText: 'Select Product Color',
          multi: true,
          items: FilterOptions.colorOptions,
          onSelected: (value) =>
              ref.read(addProductVmProvider.notifier).updateColor(value),
        );
      },
    );
  }

  Widget _buildMeasurementToggle(
    AddProductState viewModel,
    ThemeData wayaTheme,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Switch(
          value: viewModel.includeMeasurement,
          onChanged: (value) => ref
              .read(addProductVmProvider.notifier)
              .updateIncludeMeasurement(value),
        ),
        const Gap(10),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Include Measurements",
              style: wayaTheme.textTheme.titleMedium,
            ),
            const Gap(6),
            Text(
              "Enter Dimensions of the product (in cm)",
              style: wayaTheme.textTheme.hintStyle,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMeasurementFields(ThemeData wayaTheme) {
    return Column(
      children: [
        _buildTextFormField(
          controller: productHeightController,
          label: 'Product Height',
          hintText: 'Enter Product Height',
          validator: () => null,
          wayaTheme: wayaTheme,
          keyboardType: TextInputType.number,
        ),
        const Gap(10),
        _buildTextFormField(
          controller: productWidthController,
          label: 'Product Width',
          hintText: 'Enter Product Width',
          validator: () => null,
          wayaTheme: wayaTheme,
          keyboardType: TextInputType.number,
        ),
        const Gap(10),
        _buildTextFormField(
          controller: productDepthController,
          label: 'Product Depth',
          hintText: 'Enter Product Depth',
          validator: () => null,
          wayaTheme: wayaTheme,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}
