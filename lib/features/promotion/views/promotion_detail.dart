import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/waya_helpers.dart';
import 'package:wayagram/features/promotion/data/models/promotion_response_model.dart';
import 'package:wayagram/features/promotion/vm/promotion_vm.dart';
import 'package:wayagram/features/promotion/widgets/analytics_widget.dart';
import 'package:wayagram/features/promotion/widgets/promoted_widget.dart';
import 'package:wayagram/features/shop/seller/views/manage_shop/widgets/inventory_widget.dart';

class PromotionDetail extends ConsumerStatefulWidget {
  static const route = "/promotion-detail";
  final String id;
  const PromotionDetail({super.key, required this.id});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PromotionDetail();
}

class _PromotionDetail extends ConsumerState<PromotionDetail> {
  @override
  void initState() {
    //  final promoId = args != null && args['id'] != null ? args['id
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      await ref
          .read(promoteVmProvider.notifier)
          .getSinglePromo(id: args?['id'] ?? "");
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(promoteVmProvider);
    final wayaTheme = Theme.of(context);

    return WayaScaffold(
      isLoading: state.loadingPromos,
      isScrollable: true,
      title: state.singlePromotion?.promotion?.name ?? "Promotion Detail",
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Gap(3),
                    Text(
                      "Here is a full analytics of your promotion",
                      style: wayaTheme.textTheme.descriptionStyle.copyWith(
                        color: wayaTheme.colorScheme.greyColor400,
                        fontWeight: FontWeight.w400,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Gap(15),
            Row(
              spacing: 6,
              children: [
                Expanded(
                  child: InventoryWidget(
                    metrics:
                        "NGN${state.singlePromotion?.promotion?.budget ?? "0"}",

                    color: wayaTheme.colorScheme.transparent,
                    title: "Promotion Cost",
                    border: Border.all(
                      width: 1,
                      color: wayaTheme.colorScheme.greyColor300,
                    ),
                  ),
                ),
                Expanded(
                  child: InventoryWidget(
                    metrics: state.singlePromotion?.views.toString() ?? "0",
                    color: wayaTheme.colorScheme.transparent,
                    title: "Views",
                    border: Border.all(
                      width: 1,
                      color: wayaTheme.colorScheme.greyColor300,
                    ),
                  ),
                ),
              ],
            ),
            Gap(6.h),
            SizedBox(
              width: double.infinity,
              child: InventoryWidget(
                metrics: state.singlePromotion?.views.toString() ?? "0",
                color: wayaTheme.colorScheme.transparent,
                title: "Clicks",
                border: Border.all(
                  width: 1,
                  color: wayaTheme.colorScheme.greyColor300,
                ),
              ),
            ),
            Gap(15.h),
            Text(
              "Promotion Details",
              style: wayaTheme.textTheme.descriptionStyle.copyWith(
                color: wayaTheme.colorScheme.greyColor400,
                fontWeight: FontWeight.w400,
                fontSize: 13.sp,
              ),
            ),
            Gap(15.h),
            Text(
              "Age group",
              style: wayaTheme.textTheme.titleMedium?.copyWith(),
            ),

            Text(
              "${getMapData(state.singlePromotion?.analyticsData?.ageGroups)}",
              style: wayaTheme.textTheme.descriptionStyle.copyWith(
                color: wayaTheme.colorScheme.greyColor400,
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
            ),
            Gap(5.h),

            Text(
              "Gender group",
              style: wayaTheme.textTheme.titleMedium?.copyWith(),
            ),
            Text(
              "${getMapData(state.singlePromotion?.analyticsData?.genderGroups)}",
              style: wayaTheme.textTheme.descriptionStyle.copyWith(
                color: wayaTheme.colorScheme.greyColor400,
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
            ),
            Gap(5.h),
            Text(
              "Location group",
              style: wayaTheme.textTheme.titleMedium?.copyWith(),
            ),
            Text(
              "${getMapData(state.singlePromotion?.analyticsData?.locationGroups)}",
              style: wayaTheme.textTheme.descriptionStyle.copyWith(
                color: wayaTheme.colorScheme.greyColor400,
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
            ),
            Gap(5.h),
            Gap(5.h),

            Text(
              "Date From: ${WayaHelpers.formatDateString(state.singlePromotion?.promotion?.startDate.toString())}",
              style: wayaTheme.textTheme.titleMedium?.copyWith(),
            ),
            Text(
              "Date To: ${WayaHelpers.formatDateString(state.singlePromotion?.promotion?.endDate.toString())}",
              style: wayaTheme.textTheme.titleMedium?.copyWith(),
            ),
          ],
        ),
      ),
    );
  }

  String getText(PromotionResponse promo) {
    if (promo.contentType == 'post') {
      return promo.contentData?["content"] ?? "";
    } else if (promo.contentType == 'event') {
      return promo.contentData?["title"] ?? "";
    } else if (promo.contentType == 'product') {
      return promo.contentData?["productName"] ?? "";
    } else if (promo.contentType == 'contest') {
      return promo.contentData?["title"] ?? "";
    } else if (promo.contentType == 'moment') {
      return promo.contentData?["productName"] ?? "Moment";
    } else if (promo.contentType == 'quotation') {
      return promo.contentData?["productName"] ?? "";
    } else if (promo.contentType == 'page') {
      return promo.contentData?["name"] ?? "";
    } else if (promo.contentType == 'groups') {
      return promo.contentData?["name"] ?? "";
    } else if (promo.contentType == 'donation') {
      return promo.contentData?["title"] ?? "";
    } else if (promo.contentType == 'poll_and_voting') {
      return promo.contentData?["question"] ?? "";
    } else {
      return "";
    }
  }

  String getMapData(Map<String, dynamic>? ageGroups) {
    String result = '';
    ageGroups?.forEach((key, value) {
      result += '$key: $value, \n';
    });
    return result;
  }
}
