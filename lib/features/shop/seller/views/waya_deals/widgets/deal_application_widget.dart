import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/shop/seller/data/model/seller_product_response_model.dart';
import 'package:wayagram/features/shop/seller/views/dialogs/deal_application_status.dart';

class DealApplicationWidget extends ConsumerStatefulWidget {
  final SellerProduct product;
  const DealApplicationWidget({super.key, required this.product});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _DealApplicationWidgetState();
}

class _DealApplicationWidgetState extends ConsumerState<DealApplicationWidget> {
  @override
  Widget build(
    BuildContext context,
  ) {
    final wayaTheme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    final String image =
        widget.product.images.isEmpty ? "" : widget.product.images[0];
    String status = widget.product.wayagramDeal;
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            await WayaUtils.showModalSheet(context,
                child: DealApplicationStatus(product: widget.product));
          },
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
            decoration: BoxDecoration(
              color: wayaTheme.colorScheme.scaffoldColor,
              border: Border.all(
                  color: wayaTheme.colorScheme.greyColor200, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    WayaImage(
                      imageUrl: image,
                      height: 70,
                      width: 50,
                      fit: BoxFit.contain,
                      radius: BorderRadius.circular(8),
                    ),
                    const Gap(5),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: width * 0.3,
                          child: Text(
                            widget.product.name,
                            style: TextStyle().wayaCopyWith(
                                color: wayaTheme.colorScheme.customBlack,
                                fontWeight: FontWeight.w500,
                                fontSize: 14.sp),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Gap(5),
                        Text(
                          status.capitalizeFirst,
                          style: TextStyle().wayaCopyWith(
                              color: status == 'approved'
                                  ? wayaTheme.colorScheme.success
                                  : status == 'pending'
                                      ? wayaTheme.colorScheme.pending
                                      : wayaTheme.colorScheme.error,
                              fontWeight: FontWeight.w500,
                              fontSize: 11.sp),
                        )
                      ],
                    )
                  ],
                ),
                Text(
                  WayaHelpers.formatPrice(
                      double.parse(widget.product.price ?? '').toInt()),
                  style: wayaTheme.textTheme.bodyXtraMedium
                      .copyWith(fontWeight: FontWeight.w600),
                )
              ],
            ),
          ),
        ),
        const Gap(10),
      ],
    );
  }
}
