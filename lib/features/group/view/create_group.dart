import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/group/vm/group_vm.dart';

class CreateGroup extends ConsumerStatefulWidget {
  static const route = '/createGroup';
  const CreateGroup({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CreateGroupState();
}

class _CreateGroupState extends ConsumerState<CreateGroup> {
  final _formKey = GlobalKey<FormState>();
  final groupController = TextEditingController();
  final descriptionController = TextEditingController();

  bool sel = false;
  bool sel2 = false;

  File? _selectedImage; // Holds the selected image
  File? _coverImage; // Holds the selected image

  Future<void> _pickImage() async {
    final pickedFile = await WayaUtils.pickAndCropImage(16, 9);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = pickedFile;
      });
    }
  }

  Future<void> _pickCoverImage() async {
    final pickedFile = await WayaUtils.pickAndCropImage(1, 1);
    if (pickedFile != null) {
      setState(() {
        _coverImage = pickedFile;
      });
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(groupVmProvider.notifier).fetchCategory();
    });
    super.initState();
  }

  @override
  void dispose() {
    groupController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(groupVmProvider);
    final wayaTheme = Theme.of(context);
    return WayaScaffold(
      title: "Create a Group",
      onTapBackButton: () {
        WayaNav.goBack();
      },
      isLoading: viewModel.isLoading,
      isScrollable: true,
      appBarTrailing: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: WayaButton(
          callback: !viewModel.isLoading
              ? () async {
                  if (!sel && !sel2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Select group type',
                          style: TextStyle(
                            fontFamily: WayaConstants.fontFamily,
                            fontSize: 12.sp,
                          ),
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  } else if (!(_selectedImage?.existsSync() ?? false) ||
                      !(_coverImage?.existsSync() ?? false)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'You must add a cover photo and profile image',
                          style: TextStyle(
                            fontFamily: WayaConstants.fontFamily,
                            fontSize: 12.sp,
                          ),
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                  //? Since there are no immediately noticeable issues, continue.
                  else if (_formKey.currentState!.validate()) {
                    WayaNav.toNamed(
                      "/confirmGroupDetails",
                      arguments: {
                        'image': _selectedImage,
                        'coverImage': _coverImage,
                        'groupName': groupController.text,
                        'groupDesc': descriptionController.text,
                        'type': sel ? 'Public Group' : 'Private Group',
                      },
                    );
                  }
                }
              : null,
          text: 'Create',
          horizontalPadding: 12,
          textStyle: WayaTextStyles.bodySmall.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.white,
          ),
          height: 30,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: WayaColors.primaryBrown50,
                          borderRadius: BorderRadius.circular(0),
                          image: _selectedImage != null
                              ? DecorationImage(
                                  image: FileImage(_selectedImage!),
                                  fit: BoxFit.cover,
                                )
                              : const DecorationImage(
                                  image: AssetImage(
                                    "assets/images/placeholder.png",
                                  ),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),

                      // Upload Icon Button
                      Positioned(
                        top: 140,
                        right: 10,
                        child: IconButton(
                          onPressed: _pickImage,
                          icon: Image.asset(
                            'assets/images/pages/cam.png',
                            height: 14.h,
                          ),
                          padding: const EdgeInsets.all(10),
                          constraints: BoxConstraints(),
                          color: WayaColors.greyColor600,
                        ),
                      ),
                    ],
                  ),
                  const Gap(15),
                ],
              ),
              Positioned(
                left: 16.w,
                bottom: -20.h,
                child: GestureDetector(
                  onTap: _pickCoverImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: wayaTheme.colorScheme.greyColor200,
                        backgroundImage: _coverImage != null
                            ? FileImage(_coverImage!)
                            : null,
                        child: _coverImage == null
                            ? GestureDetector(
                                onTap: _pickCoverImage,
                                child: Icon(
                                  Icons.person,
                                  color: wayaTheme.colorScheme.greyColor600,
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Gap(30),
          Text(
            'Change photo',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Color(0xff6B7280),
            ),
          ),
          const Gap(20),
          Text(
            'Group information',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Color(0xff6B7280),
            ),
          ),
          const Gap(30),
          Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormField<String>(
                  validator: (value) {
                    if (groupController.text.isEmpty) {
                      return 'Group name is required';
                    }

                    return null;
                  },
                  builder: (formState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WayaTextFormField(
                          keyboardType: TextInputType.text,
                          controller: groupController,
                          hintText: 'Enter group name here',
                          borderColor:
                              formState.hasError && groupController.text.isEmpty
                              ? wayaTheme.colorScheme.error
                              : null,
                          label: 'Group Name',
                        ),
                        if (formState.hasError && groupController.text.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              formState.errorText!,
                              style: TextStyle(
                                color: wayaTheme.colorScheme.error,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const Gap(20),
                FormField<String>(
                  validator: (value) {
                    if (descriptionController.text.isEmpty) {
                      return 'Description is required';
                    }

                    return null;
                  },
                  builder: (formState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WayaTextFormField(
                          line: 6,
                          keyboardType: TextInputType.multiline,
                          controller: descriptionController,
                          hintText: 'Describe what your group does',
                          borderColor:
                              formState.hasError &&
                                  descriptionController.text.isEmpty
                              ? wayaTheme.colorScheme.error
                              : null,
                          label: 'Group Description',
                        ),
                        if (formState.hasError &&
                            descriptionController.text.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              formState.errorText!,
                              style: TextStyle(
                                color: wayaTheme.colorScheme.error,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const Gap(20),
                FormField<String>(
                  validator: (value) {
                    if (viewModel.category.isEmpty) {
                      return 'Category is required';
                    }

                    return null;
                  },
                  builder: (formState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WayaSelectField<String>(
                          height: 0.2,
                          uniqueKey: 'category-type',
                          label: "Category",
                          hintText: 'Select Category',
                          value: viewModel.category.capitalizeFirst,
                          items: viewModel.categories,
                          onSelected: (value) => ref
                              .read(groupVmProvider.notifier)
                              .selectCategory(value.first),
                        ),
                        if (formState.hasError && viewModel.category.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              formState.errorText!,
                              style: TextStyle(
                                color: wayaTheme.colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const Gap(20),
              ],
            ),
          ),
          Text(
            'Group Type',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const Gap(15),
          FittedBox(
            fit: BoxFit.fitWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  splashColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                  onTap: () {
                    setState(() {
                      sel = true;
                      sel2 = false;
                    });
                  },
                  child: sel
                      ? Image.asset(
                          'assets/images/polls/check.png',
                          height: 20.h,
                        )
                      : Image.asset(
                          'assets/images/polls/uncheck.png',
                          height: 20.h,
                        ),
                ),
                const Gap(10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Public Group",
                      style: wayaTheme.textTheme.titleMedium,
                    ),
                    const Gap(6),
                    FittedBox(
                      fit: BoxFit.contain,
                      child: Text(
                        "Everyone on or off Wayagram can check out posts created\nfrom this group. The group will show up in search results.",
                        style: wayaTheme.textTheme.hintStyle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(15),
          FittedBox(
            fit: BoxFit.fitWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  splashColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                  onTap: () {
                    setState(() {
                      sel = false;
                      sel2 = true;
                    });
                  },
                  child: sel2
                      ? Image.asset(
                          'assets/images/polls/check.png',
                          height: 20.h,
                        )
                      : Image.asset(
                          'assets/images/polls/uncheck.png',
                          height: 20.h,
                        ),
                ),
                const Gap(10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Private Group",
                      style: wayaTheme.textTheme.titleMedium,
                    ),
                    const Gap(6),
                    Text(
                      "Not everyone can see activity on the group except invited\nmembers",
                      style: wayaTheme.textTheme.hintStyle,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(15),
        ],
      ),
    );
  }
}
