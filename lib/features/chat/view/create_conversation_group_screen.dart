import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/model/default.dart';
import 'package:wayagram/features/chat/vm/chat.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/chat/widget/chat_selection.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';

class CreateConversationGroupScreen extends ConsumerStatefulWidget {
  final List<UserDetailsModel> users;
  const CreateConversationGroupScreen({super.key, required this.users});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CreateConversationGroupScreenState();
}

class _CreateConversationGroupScreenState
    extends ConsumerState<CreateConversationGroupScreen> {
  // Providers - will be accessed safely in build method
  late final Conversation conversationNotifier;
  late final ValueNotifier<List<UserDetailsModel>> selection;
  final formKey = GlobalKey<FormState>();
  final loadingController = ValueNotifier(false);
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  bool _isInitialized = false;
  late final List<UserDetailsModel> users;
  File? selectedImage;

  void _initializeProviders() {
    if (!_isInitialized) {
      conversationNotifier = ref.read(conversationProvider.notifier);
      selection = ValueNotifier<List<UserDetailsModel>>(widget.users);
      _isInitialized = true;
    }
  }

  void chooseImage() async {
    final profileImage = await WayaUtils.pickAndCropImage();
    setState(() => selectedImage = profileImage);
  }

  @override
  void initState() {
    super.initState();
    users = widget.users;
  }

  @override
  void dispose() {
    loadingController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    if (_isInitialized) {
      selection.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize providers safely within build context
    _initializeProviders();

    // Some data.
    final theme = Theme.of(context);
    return WayaScaffold(
      title: "Create chat group",
      isScrollable: true,
      padding: EdgeInsets.all(15.h),
      appBarTrailing: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: IntrinsicHeight(
          child: WayaProgressiveButton(
            notifier: loadingController,
            callback: () async {
              if (formKey.currentState!.validate()) {
                final selectedUsers = selection.value;
                final result = await conversationNotifier.startChat(
                  ChatType.group,
                  selectedUsers.map((e) => e.id).toList(),
                  nameController.text.trim(),
                  descriptionController.text.trim(),
                  selectedImage,
                );
                if (result != null) {
                  final chatNotifier =
                      ref.read(chatProvider(result.id).notifier);
                  chatNotifier.setChat(result);
                  WayaNav.replaceNamed(
                      WayaAppRoutes.getSingleChatRoute(result.id));
                }
              }
            },
            height: null,
            verticalPadding: 6.h,
            horizontalPadding: 12.w,
            text: 'Create',
            isDisabled:
                _isInitialized ? selection.value.isEmpty : widget.users.isEmpty,
            textStyle: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.white,
            ),
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: GestureDetector(
                onTap: chooseImage,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: selectedImage == null
                        ? null
                        : Border.all(
                            color: theme.colorScheme.greyColor200,
                            width: 3,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                  ),
                  child: CircleAvatar(
                    radius: 60.r,
                    backgroundColor: theme.colorScheme.greyColor200,
                    backgroundImage: selectedImage != null
                        ? FileImage(selectedImage!)
                        : null,
                    child: selectedImage == null
                        ? WayaAssets.icons.cAttachCamera.svg(
                            colorFilter: ColorFilter.mode(
                              theme.colorScheme.greyColor600,
                              BlendMode.srcIn,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'Group Information',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                color: theme.colorScheme.greyColor400,
              ),
            ),
            SizedBox(height: 10.h),
            WayaFormField(
              controller: nameController,
              label: "Group Name",
              hintText: "Enter group name here",
              validator: (value) {
                if (nameController.text.trim().isEmpty) {
                  return "You are required to write the name for this group chat.";
                }
                return null;
              },
            ),
            SizedBox(height: 20.h),
            WayaFormField(
              controller: descriptionController,
              label: "Group Bio",
              hintText: "Describe the group here",
              line: 5,
              keyboardType: TextInputType.multiline,
              padding: EdgeInsets.all(15),
              validator: (value) {
                if (descriptionController.text.trim().isEmpty) {
                  return "You are required to write a bio for this group chat.";
                }
                return null;
              },
            ),
            SizedBox(height: 20.h),
            Text(
              'Added Group Members',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                color: theme.colorScheme.greyColor400,
              ),
            ),
            SizedBox(height: 10.h),
            ...List.generate(
              users.length,
              (index) {
                final user = users[index];
                return SelectUserWidget(
                  id: user.id,
                  index: index,
                  controller: selection,
                  onSelect: (selectedUser, isSelected) {
                    // The selection controller is already updated by SelectUserWidget
                    // We can optionally trigger a rebuild if needed
                    setState(() {});
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
