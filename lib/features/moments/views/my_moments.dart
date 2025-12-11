import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:svg_flutter/svg.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/moments/data/model/moment_response_model.dart';
import 'package:wayagram/features/moments/views/moment.dart';
import 'package:wayagram/features/moments/vm/moment_vm.dart';
import 'package:wayagram/features/moments/widgets/my_moment_widget.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/features/ugt/contest_dashboard.dart/contest_dashboard.dart';

class MyMoments extends ConsumerStatefulWidget {
  static const route = "/my-moments";
  const MyMoments({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MyMomentState();
}

class _MyMomentState extends ConsumerState<MyMoments> {
  late TextEditingController searchController;
  bool isSearchingFilter = true;
  String selectedFilter = "All";
  late final notifier = ref.read(momentVmProvider.notifier);
  var myFilterList = [
    MyFilterModel(text: "All", isActive: true),
    MyFilterModel(text: "Image", isActive: false),
    MyFilterModel(text: "Text", isActive: false),
  ];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifier.getUserMoments(1);
    });
    searchController = TextEditingController();
    searchController.addListener(_onSearchChanged);
    super.initState();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  List<MomentData> searchList(List<MomentData> filteredMoments, String query) {
    if (query.isEmpty) {
      return filteredMoments;
    }
    // Filter Transaction
    final List<MomentData> filteredTransaction = [];
    for (var element in filteredMoments) {
      String caption = element.caption ?? '';
      String contentType = element.contentType ?? '';
      String content = element.content ?? '';

      if (caption.toLowerCase().contains(query.toLowerCase()) ||
          contentType.toLowerCase().contains(query.toLowerCase()) ||
          content.toLowerCase().contains(query.toLowerCase())) {
        filteredTransaction.add(element);
      }
    }
    return filteredTransaction;
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void selectPresentTap(MyFilterModel e) {
    isSearchingFilter = false;
    selectedFilter = e.text;
    searchController.text = e.text;
    print("lode ${e.text}");
    if (e.text == "All") {
      searchController.text = "";
      isSearchingFilter = true;
    }
    var list = myFilterList.map((user) {
      if (user == e) {
        return MyFilterModel(
          text: user.text,
          isActive: true,
        ); // Change isActive to false
      }
      return MyFilterModel(text: user.text, isActive: false);
    }).toList();
    setState(() {
      myFilterList = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(momentVmProvider);
    final wayaTheme = Theme.of(context);
    List<MomentData> filteredMoments;

    filteredMoments = searchList(state.myMoments, searchController.text);

    // WayaUtils.search<MomentData>(state.myMoments, [
    //   'caption',
    //   'content',
    //   'contentType',
    // ], searchController.text);

    return WayaScaffold(
      isLoading: state.isLoadingUserMoments,
      title: "My Moments",
      isScrollable: false,
      backgroundColor: wayaTheme.colorScheme.scaffoldColor,
      body: Container(
        margin: EdgeInsets.fromLTRB(0, 12, 0, 0),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: wayaTheme.colorScheme.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: RefreshIndicator(
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: WayaTextFormField(
                      controller: searchController,
                      hintText: "Search moments by caption, content",
                      prefixIcon: Icon(
                        Icons.search,
                        color: wayaTheme.colorScheme.greyColor400,
                      ),
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: PopupMenuButton(
                      onSelected: (value) {},
                      position: PopupMenuPosition.under,
                      itemBuilder: (context) {
                        return [
                          ...myFilterList.map((e) {
                            return PopupMenuItem<int>(
                              value: 1,
                              child: _buildActionNav(
                                context: context,
                                onTap: () {
                                  print("ontap is here ${e.text}");
                                  selectPresentTap(e);
                                  WayaNav.goBack();
                                  // postNotifier.updateFilter(e.text);
                                },
                                asset: WayaAssets.icons.mComments.svg(
                                  colorFilter: ColorFilter.mode(
                                    wayaTheme.colorScheme.customBlack,
                                    BlendMode.srcIn,
                                  ),
                                  height: 20,
                                ),
                                text: e.text,
                                isActive: e.isActive,
                                color: wayaTheme.colorScheme.customBlack,
                              ),
                            );
                          }),
                        ];
                      },
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(
                          //  margin: EdgeInsets.only(right: 20.w),
                          width: 60.w,
                          height: 45.h,
                          padding: REdgeInsets.symmetric(
                            vertical: 8.dg,
                            horizontal: 12.dg,
                          ),
                          decoration: BoxDecoration(
                            color: wayaTheme.colorScheme.greyColor100,
                            border: Border.all(
                              color: wayaTheme.colorScheme.greyColor300,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: WayaAssets.icons.actionFilter.svg(
                            colorFilter: ColorFilter.mode(
                              wayaTheme.colorScheme.greyColor400,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(5.w),
                ],
              ),
              const Gap(10),
              addMoment(context: context, ref: ref),
              const Gap(10),
              ListView.builder(
                itemCount: filteredMoments.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => MyMomentWidget(
                  moment: filteredMoments[index],
                  allMoments: filteredMoments,
                  index: index,
                ),
              ),
            ],
          ),
          onRefresh: () => notifier.getUserMoments(1),
        ),
      ),
    );
  }

  InkWell addMoment({required BuildContext context, required WidgetRef ref}) {
    final wayaTheme = Theme.of(context);
    return InkWell(
      splashFactory: NoSplash.splashFactory,
      onTap: () {
        WayaNav.toNamed(Moment.route);
      },
      child: Row(
        children: [
          SvgPicture.asset(WayaAssets.icons.mAddMoment.path),
          SizedBox(width: 10.w),
          Text(
            "Add New Moment",
            style: TextStyle(
              color: wayaTheme.colorScheme.customPrimary,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  InkWell _buildActionNav({
    required BuildContext context,
    required VoidCallback onTap,
    required Widget asset,
    required String text,
    required bool isActive,
    required Color color,
  }) {
    final wayaTheme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(text, style: WayaTextStyles.bodyMedium.copyWith(color: color)),
          if (isActive)
            Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: wayaTheme
                    .primaryColor, // Background color for the checkmark
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 16),
            ),
        ],
      ),
    );
  }
}
