import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/core/utils/waya_helpers.dart';
import 'package:wayagram/features/promotion/data/models/promotion_response_model.dart';
import 'package:wayagram/features/promotion/views/promotion_card.dart';
import 'package:wayagram/features/promotion/views/promotion_detail.dart';
import 'package:wayagram/features/promotion/vm/promotion_vm.dart';
import 'package:wayagram/features/shop/seller/views/manage_shop/widgets/inventory_widget.dart';

class PromotionDashboard extends ConsumerStatefulWidget {
  static const route = "/promotion-dashboard";
  const PromotionDashboard({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PromotionDashboard();
}

class _PromotionDashboard extends ConsumerState<PromotionDashboard> {
  late final notifier = ref.read(promoteVmProvider.notifier);
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await notifier.getPromos();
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
      title: "Promotions",
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    "Promotion Dashboard",
                    style: wayaTheme.textTheme.titleLarge?.copyWith(),
                  ),
                  const Gap(3),
                  Text(
                    "Here is a full analytics of your promotions",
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

          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.allPromotions.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final promo = state.allPromotions[index];
              return GestureDetector(
                onTap: () {
                  // print("Tapped on promo id: ${promo.id}");
                  WayaNav.toNamed(
                    PromotionDetail.route,
                    arguments: {'id': promo.id},
                  );
                },
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.h),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: wayaTheme.colorScheme.greyColor300,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Title ${promo.name ?? ""}",
                            style: wayaTheme.textTheme.titleMedium?.copyWith(),
                          ),
                          Gap(5.h),
                          Text(
                            "Promotion for ${promo.contentType}",
                            style: wayaTheme.textTheme.titleMedium?.copyWith(),
                          ),
                          Gap(5.h),
                          Text(
                            "Budget ${promo.budget}",
                            style: wayaTheme.textTheme.titleMedium?.copyWith(),
                          ),
                          Gap(5.h),

                          Text(
                            "Module: ${promo.contentType}",
                            style: wayaTheme.textTheme.titleMedium?.copyWith(),
                          ),
                          Text(
                            "Content Details: ${getText(promo)}",
                            style: wayaTheme.textTheme.titleMedium?.copyWith(),
                          ),
                          Gap(5.h),
                          Row(
                            children: [
                              Text(
                                "Status:",
                                style: wayaTheme.textTheme.titleMedium
                                    ?.copyWith(),
                              ),
                              Text(
                                " ${promo.status?.toUpperCase()}",
                                style: wayaTheme.textTheme.titleMedium
                                    ?.copyWith(
                                      color: promo.status == "active"
                                          ? wayaTheme.colorScheme.customPrimary
                                          : wayaTheme.colorScheme.greyColor400,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              );
            },
          ),
        ],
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
}
