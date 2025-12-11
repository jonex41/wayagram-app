import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/waya_textstyles.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';

class AdminCard extends StatelessWidget {
  final String imageUrl;
  final String rank;
  final String name;
  final String votes;
  final double? radius;
  final bool? isCenter;

  const AdminCard({
    super.key,
    required this.imageUrl,
    required this.rank,
    required this.name,
    required this.votes,
    this.isCenter = false,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Circular Image with Border
            Container(
              // padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: wayaTheme.primaryColor, width: 2),
              ),
              child: CircleAvatar(
                radius: radius ?? 35,
                backgroundColor: wayaTheme
                    .colorScheme.greyColor100, // Background color behind image
                backgroundImage: SafeImageUtils.safeNetworkImage(imageUrl),
              ),
            ),

            // Rank Badge
            Positioned(
              bottom: -25,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: wayaTheme.primaryColor,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Center(
                    child: Text(rank,
                        style: WayaTextStyles.bodyBold.copyWith(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ],
        ),
        const Gap(40),

        // Name
        Transform.translate(
          offset:
              isCenter! ? Offset(0, -5) : Offset(0, 0), // Shift up by 10 pixels

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(name,
                  textAlign: TextAlign.center,
                  style: WayaTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.bold)),

              // Votes
              Text(votes, style: WayaTextStyles.bodyBold),
            ],
          ),
        ),
      ],
    );
  }
}
