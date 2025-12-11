import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/waya_buttons.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:wayagram/core/utils/safe_image_utils.dart';
import 'package:wayagram/features/shop/seller/vm/add_product_vm.dart';
import 'package:wayagram/features/shop/widgets/upload_image.dart';

class AddProductImages extends ConsumerStatefulWidget {
  final Function gotoNextTab;
  final Function gotoPreviousTab;
  const AddProductImages({
    super.key,
    required this.gotoNextTab,
    required this.gotoPreviousTab,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AddProductImagesState();
}

class _AddProductImagesState extends ConsumerState<AddProductImages> {
  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(addProductVmProvider);
    final provider = ref.read(addProductVmProvider.notifier);

    final wayaTheme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Add Product Images", style: wayaTheme.textTheme.titleLarge),
        const Gap(5),
        Text("Upload images and review your product details before submission",
            style: wayaTheme.textTheme.hintStyle),
        const Gap(30),
        Text(
          "Product Images",
          style: wayaTheme.textTheme.hintStyle,
        ),
        const Gap(20),
        Align(
          alignment: Alignment.center,
          child: UploadProductImage(onUpload: provider.uploadImages),
        ),
        const Gap(20),
        GridView.builder(
            itemCount: viewModel.uploadedDocuments.length,
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1),
            itemBuilder: (context, index) {
              return AddedImageWidget(
                  ref: ref,
                  id: index,
                  url: viewModel.uploadedDocuments[index].url,
                  imagePath: viewModel.uploadedDocuments[index].file);
            }),
        const Gap(30),
        WayaButton(
            text: 'Review Product Details',
            callback: () {
              final isValid = provider.validateFields();
              if (!isValid) {
                return;
              }
              widget.gotoNextTab();
            }),
        const Gap(8),
        WayaButton(
            text: 'Go Back',
            color: wayaTheme.colorScheme.transparent,
            textColor: wayaTheme.colorScheme.customBlack,
            border:
                Border.all(width: 1, color: wayaTheme.colorScheme.greyColor300),
            callback: () {
              widget.gotoPreviousTab();
            })
      ],
    );
  }
}

class AddedImageWidget extends StatelessWidget {
  final WidgetRef ref;
  final int id;
  final File? imagePath;
  final String? url;

  const AddedImageWidget({
    super.key,
    required this.ref,
    this.url,
    required this.id,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final wayaTheme = Theme.of(context);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: imagePath == null
              ? Image(
                  image: SafeImageUtils.safeNetworkImageProvider(url),
                  fit: BoxFit.cover,
                  height: 100,
                  width: double.infinity,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 100,
                    width: double.infinity,
                    color: wayaTheme.colorScheme.greyColor200,
                    child: Icon(
                      Icons.image_not_supported,
                      color: wayaTheme.colorScheme.greyColor500,
                      size: 40,
                    ),
                  ),
                )
              : Image.file(
                  imagePath!,
                  fit: BoxFit.cover,
                  height: 100,
                  width: double.infinity,
                  filterQuality: FilterQuality.high,
                  scale: 1,
                ),
        ),
        Positioned(
          top: 3,
          right: 3,
          child: GestureDetector(
            onTap: () {
              ref.read(addProductVmProvider.notifier).removeFile(id);
            },
            child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: wayaTheme.colorScheme.error),
                child: Center(
                  child: Icon(
                    Icons.delete_forever_outlined,
                    size: 20,
                    color: wayaTheme.colorScheme.white,
                  ),
                )),
          ),
        )
      ],
    );
  }
}
