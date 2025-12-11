import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/view/loading_state.dart';
import 'package:wayagram/features/pages/vm/pages_vm.dart';

class ReportPage extends ConsumerStatefulWidget {
  final String currentStatus;
  final String pageId;
  final List<String> statuses;
  const ReportPage(
      {super.key,
      required this.statuses,
      required this.currentStatus,
      required this.pageId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController comment;

  late String selectedStatus;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.currentStatus;
    comment = TextEditingController();
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  void reportPage() async {
    if (selectedStatus.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a reason for reporting.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final result = await ref.read(pageVmProvider.notifier).reportPage(
          pageId: widget.pageId,
          reason: selectedStatus,
          comment: comment.text,
        );

    if (result && mounted) {
      WayaNav.goBack();
      WayaUtils.showNotice(
        context: context,
        title: "Thank you for reporting",
        onPress: () => WayaNav.goBack(),
        icon: Image.asset(
          WayaAssets.images.eCheckEvent.path,
          scale: 1.5,
        ),
        message:
            'Your report has been submitted. Our team will review the issue and take appropriate action.',
        buttonText: 'Go to Page Dashboard',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    final reportState = ref.watch(pageVmProvider);
    return SafeArea(
      child: Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 30, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Report ",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600)),
              const Gap(5),
              Text(
                  maxLines: 3,
                  "Help us improve the platform by letting us know you are reporting this group",
                  style: wayaTheme.textTheme.hintStyle),
              const Gap(30),
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: wayaTheme.colorScheme.greyColor200,
                      thickness: 1,
                    ),
                  ),
                  const Gap(10),
                  Text(
                    "Choose Reason for Reporting",
                    style: wayaTheme.textTheme.hintStyle.wayaCopyWith(
                      color: wayaTheme.colorScheme.greyColor600,
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Divider(
                      color: wayaTheme.colorScheme.greyColor200,
                      thickness: 1,
                    ),
                  ),
                ],
              ),
              const Gap(30),
              Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListView.builder(
                          itemCount: widget.statuses.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                ListTile(
                                  minTileHeight: 30,
                                  selectedTileColor:
                                      selectedStatus == widget.statuses[index]
                                          ? wayaTheme.colorScheme.scaffoldColor
                                          : null,
                                  trailing: selectedStatus ==
                                          widget.statuses[index]
                                      ? Icon(
                                          Icons.check_circle,
                                          size: 20,
                                          color:
                                              wayaTheme.colorScheme.customPrimary,
                                        )
                                      : null,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 1, horizontal: 1),
                                  title: Text(
                                    WayaHelpers.removeCamelCaseAndUnderscore(
                                        widget.statuses[index]),
                                    style: TextStyle().wayaCopyWith(
                                        color: wayaTheme.colorScheme.customBlack,
                                        fontSize: 14.sp),
                                  ),
                                  onTap: () {
                                    setState(() {
                                      selectedStatus = widget.statuses[index];
                                    });
                                  },
                                ),
                                if (index < widget.statuses.length - 1)
                                  const Gap(0), // Adjust the gap as needed
                              ],
                            );
                          }),
                      const Gap(24),
                      FormField<String>(validator: (value) {
                        return null;
                      }, builder: (formState) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WayaTextFormField(
                              line: 6,
                              keyboardType: TextInputType.text,
                              controller: comment,
                              hintText: 'Provide more detail about the issue',
                              label: 'Additional Comment (Optional)',
                            ),
                          ],
                        );
                      }),
                      const Gap(24),
                      WayaButton(
                          callback: !reportState.isReportingPage
                              ? () {
                                  reportPage();
                                }
                              : null,
                          centerWidget: LoadingState(
                              loading: reportState.isReportingPage,
                              text: "Submit Report")),
                    ],
                  )),
              const Gap(10),
              WayaButton(
                  callback: () {
                    WayaNav.goBack();
                  },
                  textColor: wayaTheme.colorScheme.greyColor500,
                  color: wayaTheme.colorScheme.transparent,
                  border: Border.all(
                      color: wayaTheme.colorScheme.greyColor500, width: 1),
                  text: 'Cancel')
            ],
          ),
        ),
      ),
    );
  }
}
