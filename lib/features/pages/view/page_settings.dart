import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';

class PageSetting extends StatefulHookConsumerWidget {
  static const route = '/pageSetting';
  const PageSetting({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PageSettingState();
}

class _PageSettingState extends ConsumerState<PageSetting>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final dynamic args = ModalRoute.of(context)?.settings.arguments;
    final wayaTheme = Theme.of(context);
    final viewModel = ref.watch(pageVmProvider);

    final followPermission = useState("Everyone");
    final commentPermission = useState("Everyone");
    final adminsCanCreate = useState(false);

    /// Everyone, invited followers, restricted followers
    ///For comments we have: Admins only, Everyone, followers
    useEffect(() {
      bool isPublic = args["isPublic"] ?? false;
      bool isCommentPermission = args["commentPermission"] ?? false;

      followPermission.value = isPublic ? "Everyone" : "Friends";
      commentPermission.value = isCommentPermission ? "Everyone" : "Friends";
      adminsCanCreate.value = args["adminsCanCreate"] ?? false;

      return null;
    }, []);

    return WayaScaffold(
      backgroundColor: Theme.of(context).colorScheme.greyColor50,
      isLoading: viewModel.isLoading,
      isScrollable: false,
      title: 'Page Settings',
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(20),
          Text(
            "Page Permission Settings",
            style: wayaTheme.textTheme.hintStyle,
          ),
          const Gap(20),
          accessType(
              "Everyone can comment",
              "Allow anyone to follow without restrictions for a more inclusive community",
              viewModel.comment, (value) {
            ref
                .read(pageVmProvider.notifier)
                .updateOpenCommentToEveryone(value);
            ref.read(pageVmProvider.notifier).updatePageSetting(
                context,
                viewModel.openToEveryone,
                value,
                viewModel.adminCanCreate,
                args['pageId']);
          }),
          const Gap(10),
          accessType(
              "Open to everyone",
              "Allow anyone to follow without restrictions for a more inclusive community",
              viewModel.openToEveryone, (value) {
            ref.read(pageVmProvider.notifier).updateOpenToEveryone(value);
            ref.read(pageVmProvider.notifier).updatePageSetting(context, value,
                viewModel.comment, viewModel.adminCanCreate, args['pageId']);
          }),
          const Gap(10),
          accessType(
              "Admins can create",
              "Allow invited admins to manage/create post",
              adminsCanCreate.value, (value) {
            ref.read(pageVmProvider.notifier).updateAdminCanCreate(value);
            ref.read(pageVmProvider.notifier).updatePageSetting(
                context,
                viewModel.openToEveryone,
                viewModel.comment,
                value,
                args['pageId']);
          }),
        ],
      ),
    );
  }

  Widget accessType(
      String title, String? subTitle, bool chk, Function(bool)? onPressed) {
    final wayaTheme = Theme.of(context);
    return Container(
      height: 88.h,
      padding:
          EdgeInsets.only(left: 10.w, right: 10.w, top: 10.h, bottom: 10.h),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12), color: Colors.white),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: wayaTheme.textTheme.titleSmall),
        subtitle: Text(
          subTitle ?? '',
          style: TextStyle().wayaCopyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.greyColor500),
        ),
        trailing: Switch(value: chk, onChanged: onPressed),
      ),
    );
  }
}
