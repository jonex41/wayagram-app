import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/interests/vm/select_interest_vm.dart';
import 'package:wayagram/features/auth/upgrade_to_business/vm/upgrade_to_business_vm.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/promotion/bottom_sheet/pay_for_promotion.dart';
import 'package:wayagram/features/promotion/data/models/create_promotion_state.dart';
import 'package:wayagram/features/promotion/data/repo/promotion_repository.dart';
import 'package:wayagram/features/promotion/views/promotion_dashboard.dart';
import 'package:wayagram/features/promotion/vm/promotion_vm.dart';
import 'package:wayagram/features/ugt/my_contest_details/upcoming_contest_details.dart';

class CreatePromotionVm extends StateNotifier<CreatePromotionState> {
  final Ref ref;
  final PromotionRepository _repository;
  CreatePromotionVm(this.ref, this._repository) : super(CreatePromotionState());

  final List<Select> genderOptions = [
    Select(label: "All", value: "all"),
    Select(label: "Male", value: "male"),
    Select(label: "Female", value: "female"),
  ];

  void selectGender(String type) {
    state = state.copyWith(gender: [type]);
  }

  Future<void> selectState(Select value) async {
    //String finalState = state.state;
    state = state.copyWith(state: value.label);
  }

  void selectStartDate({required String date, required String iso}) {
    state = state.copyWith(startDate: date);
    state = state.copyWith(startDateIso: iso);
  }

  void selectEndDate({required String date, required String iso}) {
    state = state.copyWith(endDate: date);
    state = state.copyWith(endDateIso: iso);
    try {
      DateTime date1 = DateTime.parse(state.startDate);
      DateTime date2 = DateTime.parse(date);

      // Find difference
      int differenceInDays = date2.difference(date1).inDays;
      state = state.copyWith(diffDays: "${differenceInDays + 1}");
      print("Difference in days: $differenceInDays");
    } catch (error) {
      debugPrint(error.toString());
    }
  }

  void update(Select value, String name) {
    print("${value.label} - ${value.value}-  ${value.price}");
    switch (name) {
      case "interest":
        state = state.copyWith(selectedInterest: value.value);
      case "ageRanges":
        state = state.copyWith(selectedAgeRanges: value.label);
      case "plan":
        state = state.copyWith(
          planId:
              "${value.label}- ${WayaHelpers.formatPrice(int.parse(value.price.toString()))}",
        );
        state = state.copyWith(plan: value.label);
        state = state.copyWith(selectedPlan: value);

      default:
        null;
    }
  }

  void addInterestList(Select selectedList) {
    state = state.copyWith(
      selectedInterestList: [...state.selectedInterestList, selectedList],
    );
  }

  void removeAllInterestList() {
    state = state.copyWith(selectedInterestList: []);
  }

  void removeInterestList(Select selectedList) {
    state = state.copyWith(
      selectedInterestList: state.selectedInterestList
          .where((element) => selectedList != element)
          .toList(),
    );
  }

  void addAllInterestList() {
    state = state.copyWith(selectedInterestList: [...state.interests]);
  }

  Future<void> fetchAndSetInitialState({
    required String contentType,
    required String contentId,
  }) async {
    try {
      state = state.copyWith(initialFetching: true);
      //> 1
      final promoPlans = await ref
          .read(promoteVmProvider.notifier)
          .getPlans(serviceType: contentType);

      await ref.read(promoteVmProvider.notifier).getAgeRangePromo();

      if (promoPlans != null) {
        final selPlans = promoPlans.map((c) {
          return Select(
            label: c.name ?? "",
            value: c.id ?? "",
            price: double.parse(c.basePrice ?? "0").toInt(),
          );
        }).toList();

        state = state.copyWith(promotionPlans: selPlans);
      }
      //> 2
      await getAllStates();
      print("contentId here $contentId");
      state = state.copyWith(contentId: contentId);
      state = state.copyWith(contentType: contentType);
      state = state.copyWith(userId: ConversationState.self.id);

      //> 3
      final allInterests = await ref
          .read(selectInterestProvider.notifier)
          .getInterest();

      if (allInterests != null) {
        final selInterests = allInterests
            .expand((key) => key.subcategory)
            .map((el) => Select(label: el.name, value: el.id))
            .toList();

        state = state.copyWith(interests: selInterests);
      }
    } catch (error) {
      debugPrint(error.toString());
    } finally {
      state = state.copyWith(initialFetching: false);
    }
  }

  Future<void> getAllStates() async {
    final response = await ref
        .read(upgradeToBusinessProvider.notifier)
        .fetchStates();

    if (response != null) {
      state = state.copyWith(states: response);
    }
  }

  Future<void> onSubmit({required BuildContext context}) async {
    try {
      // Select selectedPlan = state.promotionPlans.firstWhere(
      //   (c) => c.value == state.planId,
      // );
      // set the budget price   planPrice x number of days

      // start date
      //DateTime start = DateTime.parse(state.startDate);

      //end date
      // DateTime end = DateTime.parse(state.endDate);

      // number of days
      // int numberOfDays = end.difference(start).inDays;

      // if (numberOfDays < 1) {
      //   return WayaSnackBar.showToast(
      //     "Start date must be greater than end date",
      //   );
      // }

      // int budget = numberOfDays * selectedPlan.price;
      state = state.copyWith(
        budget: (state.selectedPlan?.price ?? 0) * int.parse(state.diffDays),
      );
      state = state.copyWith(selectedAgeRanges: state.selectedAgeRanges);
      await WayaUtils.showModalSheet(
        context,
        child: PayForPromotion(title: state.contentType, budget: state.budget),
      );
    } catch (error) {
      debugPrint(error.toString());
    }
  }

  void reset() {
    state = CreatePromotionState();
    ref.invalidate(promoteVmProvider);
    ref.invalidate(promotionVmProvider);
    // state.name.clear();

    // ref.invalidateSelf();
  }

  Future<void> payForPromotion({required BuildContext context}) async {
    try {
      print("here  ${state.createPromotionModel.toJson()}");
      state = state.copyWith(isLoading: true);
      final response = await _repository.createPromotion(
        state.createPromotionModel,
      );

      if (response.success) {
        WayaNav.goBack();
        if (context.mounted) {
          return WayaUtils.showNotice(
            context: context,
            title: "Your Promotion is Live!",
            buttonText: "View Promotion Analytics",
            onPress: () {
              // view analytics

              // WayaNav.goBack();
              WayaNav.toNamed(PromotionDashboard.route);
              reset();
            },
            message:
                "Your moment is now being promoted to your selected audience. Track its performance in the analytics section.",
            icon: Image.asset(WayaAssets.images.successPromote.path),
          );
        }
      } else {
        WayaSnackBar.showFlushToast('${response.responseCodeError}');
      }
    } catch (error) {
      debugPrint(error.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final promotionVmProvider =
    StateNotifierProvider<CreatePromotionVm, CreatePromotionState>((ref) {
      final repo = ref.watch(promotionRepositoryProvider);
      return CreatePromotionVm(ref, repo);
    });
