import 'dart:io';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/string_extension.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/add_business_account/vm/add_business_account_vm.dart';
import 'package:wayagram/features/auth/transaction_pin/data/model/wallet_model.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/donation/data/repo/donation_repository.dart';
import 'package:wayagram/features/donation/donation_modal/donation_modal.dart';
import 'package:wayagram/features/donation/model/all_donation_model.dart';
import 'package:wayagram/features/donation/model/applied_donation_model.dart';
import 'package:wayagram/features/donation/model/create_donation_response.dart';
import 'package:wayagram/features/donation/model/donation_category_model.dart';
import 'package:wayagram/features/donation/model/donation_setting_response.dart';
import 'package:wayagram/features/donation/model/kyc_model.dart';
import 'package:wayagram/features/donation/model/login_response.dart';
import 'package:wayagram/features/donation/model/my_donation_model.dart';
import 'package:wayagram/features/donation/model/rejected_donation_model.dart';
import 'package:wayagram/features/donation/model/single_donation_model.dart';
import 'package:wayagram/features/donation/state/donation_state.dart';
import 'package:wayagram/features/polls_and_voting/data/model/payout_commission_model.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';
import 'package:wayagram/shared/repo/upload_file_repository.dart';

part 'donation_vm.g.dart';

@riverpod
class Donation extends _$Donation {
  @override
  DonationState build() {
    return DonationState();
  }

  void reset() {
    state = DonationState(kycStatus: state.kycStatus);
  }

  // Batch update method for better performance
  void updateAllFields({
    required String title,
    required String description,
    required String solution,
    required String statement,
    required String targetAmount,
    required String minimumDonationAmount,
    required String details,
  }) {
    state = state.copyWith(
      title: title,
      description: description,
      solution: solution,
      statement: statement,
      targetAmount: targetAmount,
      minimumDonationAmount: minimumDonationAmount,
      details: details,
    );
  }

  void toggleTerm(bool? value) {
    state = state.copyWith(isAgreeToTerm: value!);
  }

  void updateAmountRaised(bool value) {
    state = state.copyWith(showAmountRaised: value);
  }

  void updateNumberOfDonors(bool value) {
    state = state.copyWith(showNumberOfDonors: value);
  }

  void updatePrivacyOption(String value) {
    state = state.copyWith(privacyOption: value);
  }

  void selectStartDate({required String date, required String iso}) {
    state = state.copyWith(startDateString: date, startDate: date);
  }

  void selectEndDate({required String date, required String iso}) {
    state = state.copyWith(endDateString: date, endDate: date);
  }

  void selectCategory(Select value) {
    state = state.copyWith(category: value.value, categoryName: value.label);
  }

  void setCategory(List<String>? categoryIds) {
    state = state.copyWith(selectedCategoryId: categoryIds);
  }

  void addFile(File file) {
    state = state.copyWith(
      donationImage: [
        DocType(
          file: file,
          type: "donation-image",
          name: file.path.split('/').last,
        ),
      ],
    );
  }

  void removeFile() {
    List<DocType> e = List.from(state.donationImage);
    e = e.where((i) => i.type != 'donation-image').toList();
    state = state.copyWith(donationImage: e);
  }

  void selectDonationCategory(String value) {
    state = state.copyWith(category: value.toLowerCase());
  }

  List<Select> donationCategory = [
    Select(label: 'School fees', value: 'School fees'),
    Select(label: 'Food', value: 'Food'),
  ];

  bool isStartDateBeforeEndDate(String startDate, String endDate) {
    DateTime start = DateTime.parse(startDate);
    DateTime end = DateTime.parse(endDate);
    return start.isBefore(end);
  }

  bool isStartTimeAfterEndTime(String startTime, String endTime) {
    List<String> startSplit = startTime.split(":");
    List<String> endSplit = endTime.split(":");

    int startMinutes = int.parse(startSplit[0]) * 60 + int.parse(startSplit[1]);
    int endMinutes = int.parse(endSplit[0]) * 60 + int.parse(endSplit[1]);

    return startMinutes > endMinutes;
  }

  Future<void> fetchCategory() async {
    try {
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getDonationCategory();

      if (response.success) {
        DonationCategoryModel responseModel = DonationCategoryModel.fromJson(
          response.data,
        );

        final List<Select>? categories = responseModel.data?.docs?.map((val) {
          return Select(
            label: '${val.title?.capitalizeFirst}',
            value: '${val.id}',
          );
        }).toList();
        categories!.insert(0, Select(label: 'All Category', value: 'idmine'));
        state = state.copyWith(categories: categories);
      }
    } catch (_) {}
  }

  Future<void> getPayoutCommission() async {
    try {
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getPayoutCommission();
      state = state.copyWith(isLoading: false);

      if (response.success) {
        PayoutCommissionModel responseModel = PayoutCommissionModel.fromJson(
          response.data,
        );
        state = state.copyWith(commission: responseModel.data?.docs?[1].rate);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
    } finally {}
  }

  Future<void> fetchDonationBasedOnCategory(String categoryName) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getDonationBasedOnCategory(
        categoryName,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(myDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  List<String> updateSelectedCategory(Select cat) {
    if (state.selected.any((i) => i == cat.value)) {
      List<String> selectedList = List.from(state.selected);
      final filtered = selectedList.where((c) => c != cat.value).toList();

      state = state.copyWith(selected: filtered);
    } else {
      List<String> selectedList = List.from(state.selected);
      selectedList.add(cat.value);

      state = state.copyWith(selected: selectedList);
    }
    return state.selected;
  }

  Future<void> makeDonation(
    String campaignId,
    int amount,
    String message,
    ctx,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.donate(
        campaignId,
        amount,
        message,
      );
      state = state.copyWith(isLoading: false);
      WayaNav.goBack();
      if (response.success && ctx.mounted) {
        final SingleDonationModel responseModel = SingleDonationModel.fromJson(
          response.data,
        );
        WayaUtils.showModalSheet(
          ctx,
          child: DonationGenerosityModal(
            campaignId: '${responseModel.data?.id}',
          ),
        );
      } else if (response.data['responseCode'] == 1620) {
        WayaUtils.showModalSheet(ctx, child: DonationUnSuccessfulModal());
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<PaginatedResult<AllDonationDocs>?> getAllDonation({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getAllCampaigns(page);
      List<AllDonationDocs>? fetchAllDonations = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      print('donationddd :${response.data}');
      if (response.success) {
        AllDonationModel responseModel = AllDonationModel.fromJson(
          response.data,
        );
        print('donationddd 2 :${responseModel.data?.docs}');
        fetchAllDonations = responseModel.data?.docs;
        print('donationddd 3');
        hasNextPage = responseModel.data?.hasNextPage;
        print('donationddd 4');
        state = state.copyWith(allDonationDocs: fetchAllDonations);
        // state = state.copyWith(allDonationDocs: fetchAllDonations);
        print('donationddd 5');
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchAllDonations!,
      );
    } catch (e) {
      print("eeeellle $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<void> getDonatedDonation(int page) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getDonatedDonations(page);
      state = state.copyWith(isLoading: false);

      if (response.success) {
        AppliedDonationModel responseModel = AppliedDonationModel.fromJson(
          response.data,
        );
        state = state.copyWith(appliedDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<bool> verifyWalletPin(String pin, ctx) async {
    final donationRepository = ref.read(donationRepositoryProvider);
    final response = await donationRepository.confirmWalletPin(
      ConfirmWalletPin(userId: ConversationState.self.id, pin: pin),
    );
    if (response.success) {
      return true;
    } else if (response.data['error'] == 'User hasn\'t set wallet pin yet') {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            'Kindly set your wallet pin',
            style: TextStyle(
              fontFamily: WayaConstants.fontFamily,
              fontSize: 12.sp,
            ),
          ),
          backgroundColor: WayaColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      return false;
    }
    return false;
  }

  Future<void> editCampaign(
    BuildContext ctx,
    String amount,
    String campaignId,
  ) async {
    try {
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.updateDonation(
        amount,
        campaignId,
      );
      state = state.copyWith(isLoading: false);
      //? If this is fine...
      if (response.success && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              'Minimum amount updated successfully!',
              style: TextStyle(
                fontFamily: WayaConstants.fontFamily,
                fontSize: 12.sp,
              ),
            ),
            backgroundColor: WayaColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> onSubmit(
    String title,
    String description,
    String solution,
    String impact,
    targetAmount,
    minimumAmount,
    String privacy,
    String expirationDate,
    List<DocType> image,
    String startDate,
    category,
    bool showRaised, {
    required BuildContext context,
  }) async {
    try {
      // validate image
      if (state.donationImage.isEmpty) {
        WayaSnackBar.showToast("Add an Image");
        return;
      }

      // validate date
      if (isStartDateBeforeEndDate(state.startDate, state.endDate) == false) {
        WayaSnackBar.showToast("Start date must be before the end date");
        return;
      }

      state = state.copyWith(isLoading: true);
      final uploadFileRepository = ref.read(uploadFileRepositoryProvider);
      final image = state.donationImage[0].file == null
          ? state.donationImage[0].url
          : await WayaUtils.uploadFile(
              file: state.donationImage[0].file!,
              repository: uploadFileRepository,
            );

      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.createCampaign(
        title,
        description,
        solution,
        impact,
        targetAmount,
        minimumAmount,
        privacy,
        expirationDate,
        image!,
        startDate,
        category,
        showRaised,
      );

      if (response.success) {
        if (context.mounted) {
          CreateDonationResponse createDonationResponse =
              CreateDonationResponse.fromJson(response.data);
          WayaUtils.showModalSheet(
            context,
            child: DonationSuccessModal(
              url: '${createDonationResponse.data?.id}',
            ),
          );
        }
      } else {
        WayaSnackBar.showToast(response.data['message'] ?? "An error occurred");
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getMyDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getMyCampaigns(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(myDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getMyLiveDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getMyCampaigns(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(myLiveDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getApprovedDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getApprovedDonation(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(approvedDonations: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getClosedDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getClosedDonation(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(closedDonations: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getAppliedDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getAppliedDonation(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(myDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getPendingDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getAppliedDonation(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(pendingDonations: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getRejectedDonation() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getRejectedDonation(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        RejectedDonationModel responseModel = RejectedDonationModel.fromJson(
          response.data,
        );
        state = state.copyWith(rejectedDonations: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getMyKYC() async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getMyKYC(
        ConversationState.self.id,
      );
      state = state.copyWith(isLoading: false);

      if (response.success) {
        KycModel responseModel = KycModel.fromJson(response.data);
        LoginResponse loginResponse = LoginResponse.fromJson(response.data);
        state = state.copyWith(
          kycStatus: responseModel.data?.status,
          accountType: loginResponse.data?.userdata?.business,
          kycMessage: responseModel.message,
        );
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<void> getSingleDonation(String campaignId) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getMyCampaigns(campaignId);
      state = state.copyWith(isLoading: false);

      if (response.success) {
        MyDonationModel responseModel = MyDonationModel.fromJson(response.data);
        state = state.copyWith(myDonationDocs: responseModel.data?.docs);
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<MyDonationDocs?> getSingleCampaign(String id) async {
    try {
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getSingleCampaign(id);
      MyDonationDocs? donation;
      if (response.success) {
        donation = MyDonationDocs.fromJson(response.data['data']);
      }

      return donation;
    } catch (_) {
      return null;
    }
  }

  Future<void> getOneDonation(String id) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getSingleCampaign(id);
      // API call
      state = state.copyWith(isLoading: false);
      print("response data: ${response.data}");
      if (response.success) {
        SingleDonationModel responseModel = SingleDonationModel.fromJson(
          response.data,
        );
        state = state.copyWith(
          donationId: '${responseModel.data?.id}',
          donationTitle: '${responseModel.data?.title}',
          donationCount: '${responseModel.data?.donationCount}',
          donationDescription: '${responseModel.data?.description}',
          donationAmountRaised: '${responseModel.data?.amountRaised}',
          donationImpact: '${responseModel.data?.impact}',
          donationMinimumDonationAmount:
              '${responseModel.data?.minimumDonationAmount}',
          donationShowRaised: '${responseModel.data?.showRaised}',
          donationSolution: '${responseModel.data?.solution}',
          donationImageUrl: '${responseModel.data?.imageURL}',
          donationTargetAmount: '${responseModel.data?.targetAmount}',
          donationPrivacy: '${responseModel.data?.privacy}',
          startDate: '${responseModel.data?.startDate}',
          organizerId: '${responseModel.data?.organizerId}',
          endDate: '${responseModel.data?.expirationDate}',
          daysLeft:
              '${DateTime.parse('${responseModel.data?.expirationDate}').difference(DateTime.parse('${responseModel.data?.startDate}')).inDays}',
        );
      } else {}
    } catch (_) {
    } finally {}
  }

  Future<bool?> updateDonationSettings({
    bool notifyFriends = false,
    bool makeDonationsPublic = false,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.updateDonationSettings(
        notifyFriends,
        makeDonationsPublic,
      );
      bool isSuccess = false;
      if (response.success) {
        isSuccess = true;
      } else {
        isSuccess = false;
      }

      return isSuccess;
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<DonationSettingsModel?> getDonationSettings() async {
    try {
      final donationRepository = ref.read(donationRepositoryProvider);
      final response = await donationRepository.getDonationSettings();

      if (response.success) {
        DonationSettingsModel shopMetricResponse =
            DonationSettingsModel.fromJson(response.data);

        return shopMetricResponse;
      }
    } catch (_) {}
    return null;
  }
}
