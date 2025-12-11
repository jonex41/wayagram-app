import 'dart:async';
import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/extension/text_theme_extension.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/theme/extension/textstyle_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/add_business_account/widget/add_document_widget.dart';
import 'package:wayagram/features/donation/vm/donation_vm.dart';
import 'package:wayagram/features/event/widgets/event_date_widget.dart';
import 'package:wayagram/shared/components/radio_select.dart';
import 'package:wayagram/shared/features/browser/activity.dart';

class CreateNewDonation extends ConsumerStatefulWidget {
  final Function gotoNextTab;
  final Function gotoPreviousTab;
  const CreateNewDonation({
    super.key,
    required this.gotoPreviousTab,
    required this.gotoNextTab,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CreateNewDonationState();
}

class _CreateNewDonationState extends ConsumerState<CreateNewDonation> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController solutionController;
  late final TextEditingController statementContoller;
  late final TextEditingController targetAmountController;
  late final TextEditingController minimumDonationAmount;
  late final TextEditingController detailsController;

  bool public = false;
  bool private = false;

  Timer? _debounceTimer;
  late final VoidCallback _allFieldsListener;

  @override
  void initState() {
    super.initState();

    final viewModel = ref.read(donationProvider);

    titleController = TextEditingController(text: viewModel.title);
    descriptionController = TextEditingController(text: viewModel.description);
    solutionController = TextEditingController(text: viewModel.solution);
    statementContoller = TextEditingController(text: viewModel.statement);
    targetAmountController = TextEditingController(
      text: viewModel.targetAmount,
    );
    minimumDonationAmount = TextEditingController(
      text: viewModel.minimumDonationAmount,
    );
    detailsController = TextEditingController(text: viewModel.details);

    _allFieldsListener = () {
      _debounceTimer?.cancel();

      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        if (mounted) {
          ref
              .read(donationProvider.notifier)
              .updateAllFields(
                title: titleController.text,
                description: descriptionController.text,
                solution: solutionController.text,
                statement: statementContoller.text,
                targetAmount: targetAmountController.text
                    .replaceAll(",", "")
                    .split(".")
                    .first,
                minimumDonationAmount: minimumDonationAmount.text
                    .replaceAll(",", "")
                    .split(".")
                    .first,
                details: detailsController.text,
              );
        }
      });
    };

    // Add the same listener to all controllers
    titleController.addListener(_allFieldsListener);
    descriptionController.addListener(_allFieldsListener);
    solutionController.addListener(_allFieldsListener);
    statementContoller.addListener(_allFieldsListener);
    targetAmountController.addListener(_allFieldsListener);
    minimumDonationAmount.addListener(_allFieldsListener);
    detailsController.addListener(_allFieldsListener);

    // Fetch categories after initialization
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(donationProvider.notifier).fetchCategory();
    });
  }

  @override
  void dispose() {
    // Cancel debounce timer
    _debounceTimer?.cancel();

    // Remove listener from all controllers
    titleController.removeListener(_allFieldsListener);
    descriptionController.removeListener(_allFieldsListener);
    solutionController.removeListener(_allFieldsListener);
    statementContoller.removeListener(_allFieldsListener);
    targetAmountController.removeListener(_allFieldsListener);
    minimumDonationAmount.removeListener(_allFieldsListener);
    detailsController.removeListener(_allFieldsListener);

    // Dispose controllers
    titleController.dispose();
    descriptionController.dispose();
    solutionController.dispose();
    statementContoller.dispose();
    targetAmountController.dispose();
    minimumDonationAmount.dispose();
    detailsController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final key = 'add-donation';
    final viewModel = ref.watch(donationProvider);
    final wayaTheme = Theme.of(context);
    final selectedOption = ref.watch(radioSelectProvider(key));

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Create a New Donation", style: wayaTheme.textTheme.titleLarge),
        const Gap(5),
        Text(
          "Start by selecting the basic details about your donation",
          style: wayaTheme.textTheme.hintStyle.copyWith(
            color: wayaTheme.colorScheme.greyColor500,
            fontSize: 16.sp,
            fontFamily: WayaConstants.fontFamily,
            fontWeight: FontWeight.w400,
          ),
        ),
        const Gap(30),
        Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AddDocumentWidget(
                addFile: ref.read(donationProvider.notifier).addFile,
                removeFile: ref.read(donationProvider.notifier).removeFile,
                title: viewModel.donationImage.isNotEmpty
                    ? viewModel.donationImage[0].name
                    : "Upload Event Thumbnail",
                isUploaded: viewModel.donationImage.isNotEmpty,
                description: "IMG , JPG Format",
              ),
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (titleController.text.isEmpty) {
                    return 'Title is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.text,
                        controller: titleController,
                        hintText: 'e.g., Help Build a Community Library',
                        borderColor:
                            formState.hasError && titleController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Cause Title',
                      ),
                      if (formState.hasError && titleController.text.isEmpty)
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
              const Gap(10),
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
                        keyboardType: TextInputType.text,
                        controller: descriptionController,
                        line: 4,
                        hintText:
                            'Provide detailed information about the issue or challenge you\'re addressing',
                        borderColor:
                            formState.hasError &&
                                descriptionController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Cause Description',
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
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (solutionController.text.isEmpty) {
                    return 'Solution is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.text,
                        controller: solutionController,
                        line: 4,
                        hintText:
                            'Explain your solution and why you need this specific amount.',
                        borderColor:
                            formState.hasError &&
                                solutionController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Proposed Solution',
                      ),
                      if (formState.hasError && solutionController.text.isEmpty)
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
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (statementContoller.text.isEmpty) {
                    return 'Statement is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.multiline,
                        controller: statementContoller,
                        line: 4,
                        hintText:
                            ' Describe how this donation will positively affect the community or individuals.',
                        borderColor:
                            formState.hasError &&
                                statementContoller.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Impact Statement',
                      ),
                      if (formState.hasError && statementContoller.text.isEmpty)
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
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (targetAmountController.text.isEmpty) {
                    return 'Amount is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.number,
                        controller: targetAmountController,
                        hintText: 'e.g., 500,000',
                        inputFormatters: [
                          CurrencyTextInputFormatter.currency(
                            name: 'NGN',
                            symbol: '',
                            locale: 'en_NG',
                          ),
                        ],
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Text(
                            "NGN",
                            style: wayaTheme.textTheme.hintStyle,
                          ),
                        ),
                        borderColor:
                            formState.hasError &&
                                targetAmountController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Target Amount',
                      ),
                      if (formState.hasError &&
                          targetAmountController.text.isEmpty)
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
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (minimumDonationAmount.text.isEmpty) {
                    return 'Minimum Donation Amount is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.number,
                        controller: minimumDonationAmount,
                        hintText: 'e.g., 500,000',
                        inputFormatters: [
                          CurrencyTextInputFormatter.currency(
                            name: 'NGN',
                            symbol: '',
                            locale: 'en_NG',
                          ),
                        ],
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Text(
                            "NGN",
                            style: wayaTheme.textTheme.hintStyle,
                          ),
                        ),
                        borderColor:
                            formState.hasError &&
                                minimumDonationAmount.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Minimum Donation Amount',
                      ),
                      if (formState.hasError &&
                          minimumDonationAmount.text.isEmpty)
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
                        value: viewModel.categoryName.capitalizeFirst,
                        items: viewModel.categories,
                        onSelected: (value) {
                          if (value.isNotEmpty) {
                            ref
                                .read(donationProvider.notifier)
                                .selectCategory(value.first);
                          }
                        },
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
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Switch(
                    value: viewModel.showAmountRaised,
                    onChanged: (value) => ref
                        .read(donationProvider.notifier)
                        .updateAmountRaised(value),
                  ),
                  const Gap(10),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      "Show Amount Raised",
                      style: Theme.of(context).textTheme.bodyMedium!
                          .wayaCopyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.black,
                          ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: EventDateWidget(
                        uniqueKey: 'start-date',
                        date: viewModel.startDate,
                        formErrorMessage: "Date is required",
                        hintText: 'Select Start Date',
                        label: '',
                        selectDate: ref
                            .read(donationProvider.notifier)
                            .selectStartDate,
                      ),
                    ),
                    const Gap(6),
                    Expanded(
                      child: EventDateWidget(
                        uniqueKey: 'end-date',
                        date: viewModel.endDate,
                        formErrorMessage: "Date is required",
                        hintText: 'Select End Date',
                        label: '',
                        selectDate: ref
                            .read(donationProvider.notifier)
                            .selectEndDate,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Switch(
                    value: viewModel.showNumberOfDonors,
                    onChanged: (value) => ref
                        .read(donationProvider.notifier)
                        .updateNumberOfDonors(value),
                  ),
                  const Gap(10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Show Number of Donors",
                        style: Theme.of(context).textTheme.bodyMedium!
                            .wayaCopyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.black,
                            ),
                      ),
                      const Gap(6),
                      Text(
                        "Allow donors to view the total number of\ncontributors.",
                        style: wayaTheme.textTheme.hintStyle,
                      ),
                    ],
                  ),
                ],
              ),
              const Gap(10),
              FormField<String>(
                validator: (value) {
                  if (detailsController.text.isEmpty) {
                    return 'Fundraiser Detail is required';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.multiline,
                        controller: detailsController,
                        line: 4,
                        hintText:
                            'e.g., John Doe, 123 Charity Street, Lagos, NG',
                        borderColor:
                            formState.hasError && detailsController.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        label: 'Fundraiser Details',
                      ),
                      if (formState.hasError && detailsController.text.isEmpty)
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
              Text(
                'Privacy Options',
                style: Theme.of(context).textTheme.bodyMedium!.wayaCopyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.black,
                ),
              ),
              const Gap(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RadioSelect(
                      title: Text(
                        "Public",
                        style: wayaTheme.textTheme.titleMedium!.wayaCopyWith(
                          fontSize: 14.sp,
                          color: wayaTheme.colorScheme.customBlack,
                        ),
                      ),
                      value: 'public',
                      groupedValue: selectedOption,
                      onChanged: (value) {
                        ref.read(radioSelectProvider(key).notifier).state =
                            value;
                        ref
                            .read(donationProvider.notifier)
                            .updatePrivacyOption(value!);
                      },
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: RadioSelect(
                      title: Text(
                        "Private",
                        style: wayaTheme.textTheme.titleMedium!.wayaCopyWith(
                          fontSize: 14.sp,
                          color: wayaTheme.colorScheme.customBlack,
                        ),
                      ),
                      value: 'private',
                      groupedValue: selectedOption,
                      onChanged: (value) {
                        ref.read(radioSelectProvider(key).notifier).state =
                            value;

                        ref
                            .read(donationProvider.notifier)
                            .updatePrivacyOption(value!);
                      },
                    ),
                  ),
                ],
              ),
              const Gap(15),
              Row(
                children: [
                  Checkbox(
                    value: viewModel.isAgreeToTerm,
                    onChanged: (value) {
                      ref.read(donationProvider.notifier).toggleTerm(value);
                    },
                  ),
                  Expanded(
                    child: RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "I agree to the ",
                            style: WayaTextStyles.bodySmall,
                          ),
                          TextSpan(
                            text: "Terms and conditions ",
                            style: WayaTextStyles.smallActiveLinkStyle,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async => await WayaNav.to(
                                transition: WayaTransition.circularReveal,
                                duration: const Duration(milliseconds: 500),
                                WayaBrowserView(
                                  name: "Terms and Conditions",
                                  url: "https://wayagram.ng/terms",
                                ),
                              ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              WayaButton(
                isDisabled: !viewModel.isAgreeToTerm,
                callback: () async {
                  if (_formKey.currentState!.validate()) {
                    widget.gotoNextTab();
                    //print(viewModel.targetAmount);
                  }
                },
                text: 'Confirm Donation Details',
              ),
            ],
          ),
        ),
        const Gap(8),
        WayaButton(
          text: 'Go Back',
          color: wayaTheme.colorScheme.transparent,
          textColor: wayaTheme.colorScheme.customBlack,
          border: Border.all(
            width: 1,
            color: wayaTheme.colorScheme.greyColor300,
          ),
          callback: () {
            WayaNav.goBack();
          },
        ),
      ],
    );
  }
}
