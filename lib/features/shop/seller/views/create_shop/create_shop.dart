import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/view/loading_state.dart';
import 'package:wayagram/features/shop/seller/data/model/create_shop_state.dart';
import 'package:wayagram/features/shop/seller/views/create_shop/vm/create_additional_shop_vm.dart';
import 'package:wayagram/features/shop/widgets/upload_image.dart';

class CreateShop extends ConsumerStatefulWidget {
  static const route = '/create-shop';
  const CreateShop({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CreateShopState();
}

class _CreateShopState extends ConsumerState<CreateShop> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _initializeArgs();
      ref.read(createAdditionalShopVmProvider.notifier).fetchStates();
    });
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _pickerImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        File file = File(pickedFile.path);
        ref.read(createAdditionalShopVmProvider.notifier).uploadFile(file);
      }
    } catch (_) {}
  }

  void _initializeArgs() {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is UpdateShopArg) {
      ref
          .read(createAdditionalShopVmProvider.notifier)
          .initializeEdit(args.singleShop);

      final state = ref.read(createAdditionalShopVmProvider);
      _nameController.text = state.name;
      _phoneController.text = state.phone;
      _emailController.text = state.email;
      _descriptionController.text = state.description;
      _addressController.text = state.address;
    }
  }

  String get title {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is UpdateShopArg) {
      return 'Edit Shop';
    }
    return 'Create Shop';
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(createAdditionalShopVmProvider);
    return WayaScaffold(
      isLoading: viewModel.isLoading,
      isScrollable: true,
      title: title,
      onTapBackButton: () => WayaNav.goBack(),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UploadLogo(
              imagePath: viewModel.image,
              url: viewModel.url,
              isEditingMode: viewModel.isEditingMode,
              onUpload: () => _pickerImage(),
            ),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (_nameController.text.isEmpty) {
                return 'Name is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaTextFormField(
                    keyboardType: TextInputType.text,
                    controller: _nameController,
                    hintText: 'Enter Shop Name',
                    borderColor:
                        formState.hasError && _nameController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                    label: 'Shop Name',
                  ),
                  if (formState.hasError && _nameController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (_phoneController.text.isEmpty) {
                return 'Phone is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Phone Number",
                    style: Theme.of(context).textTheme.bodyMedium?.wayaCopyWith(
                          fontSize: 14.sp,
                          color: wayaTheme.colorScheme.greyColor900,
                        ),
                  ),
                  const Gap(3),
                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 90,
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: wayaTheme.colorScheme.greyColor300,
                                width: 1),
                            borderRadius:
                                BorderRadius.all(Radius.circular(6.0))),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/onboarding/flag.png',
                              width: 30,
                              height: 30,
                            ),
                            const Gap(3),
                            Text(
                              "+234",
                              style: wayaTheme.textTheme.hintStyle,
                            )
                          ],
                        ),
                      ),
                      const Gap(4),
                      Expanded(
                        child: WayaTextFormField(
                          keyboardType: TextInputType.phone,
                          controller: _phoneController,
                          hintText: '000-000-000',
                          borderColor: formState.hasError &&
                                  _phoneController.text.isEmpty
                              ? wayaTheme.colorScheme.error
                              : null,
                        ),
                      )
                    ],
                  ),
                  if (formState.hasError && _phoneController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (_emailController.text.isEmpty) {
                return 'Email is required';
              }
              final RegExp regexp = RegExp(r'^[^@]+@[^@]+\.[^@]+');
              if (!regexp.hasMatch(_emailController.text)) {
                return 'Invalid email address';
              }
              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaTextFormField(
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailController,
                    hintText: 'example@gmail.com',
                    borderColor:
                        formState.hasError && _emailController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                    label: 'Email Address',
                  ),
                  if (formState.hasError && _emailController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (_descriptionController.text.isEmpty) {
                return 'Description is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaTextFormField(
                    line: 6,
                    keyboardType: TextInputType.text,
                    padding: EdgeInsets.all(10),
                    controller: _descriptionController,
                    hintText: 'Enter Shop Description',
                    borderColor: formState.hasError &&
                            _descriptionController.text.isEmpty
                        ? wayaTheme.colorScheme.error
                        : null,
                    label: 'Shop Description',
                  ),
                  if (formState.hasError && _descriptionController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (viewModel.state.isEmpty) {
                return 'State is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaSelectField<String>(
                      uniqueKey: 'shop-state',
                      label: "State",
                      value: viewModel.state,
                      hintText: 'Select State',
                      items: viewModel.states,
                      onSelected: (value) {
                        if (value.isEmpty) return;
                        ref
                            .read(createAdditionalShopVmProvider.notifier)
                            .selectState(value.first);
                      }),
                  if (formState.hasError && viewModel.state.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (viewModel.lga.isEmpty) {
                return 'LGA is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaSelectField<String>(
                      uniqueKey: 'shop-lga',
                      label: "LGA",
                      hintText: 'Select LGA',
                      value: viewModel.lga,
                      items: viewModel.lgas,
                      onSelected: (value) {
                        if (value.isEmpty) return;
                        ref
                            .read(createAdditionalShopVmProvider.notifier)
                            .selectLGA(value.first);
                      }),
                  if (formState.hasError && viewModel.lga.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(10),
            FormField<String>(validator: (value) {
              if (_addressController.text.isEmpty) {
                return 'Address is required';
              }

              return null;
            }, builder: (formState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WayaTextFormField(
                    keyboardType: TextInputType.streetAddress,
                    controller: _addressController,
                    hintText: 'Enter Shop Address',
                    borderColor:
                        formState.hasError && _addressController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                    label: 'Shop Address',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: wayaTheme.colorScheme.greyColor300,
                      size: 24,
                    ),
                  ),
                  if (formState.hasError && _addressController.text.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        formState.errorText!,
                        style: TextStyle(
                            color: wayaTheme.colorScheme.error,
                            fontSize: 12.sp),
                      ),
                    ),
                ],
              );
            }),
            const Gap(30),
            WayaButton(
              callback: !viewModel.isLoading
                  ? () async {
                      if (_formKey.currentState?.validate() == true) {
                        await ref
                            .read(createAdditionalShopVmProvider.notifier)
                            .createSellerShop(
                              _nameController.text,
                              _phoneController.text,
                              _emailController.text,
                              _addressController.text,
                              _descriptionController.text,
                            );
                      }
                    }
                  : null,
              centerWidget:
                  LoadingState(loading: viewModel.isLoading, text: 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
