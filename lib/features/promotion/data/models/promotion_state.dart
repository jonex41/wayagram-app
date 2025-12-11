import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/features/promotion/data/models/promotion_age_model.dart';
import 'package:wayagram/features/promotion/data/models/promotion_plan_response_model.dart';

import 'package:wayagram/features/promotion/data/models/promotion_response_model.dart'
    hide Data;
import 'package:wayagram/features/promotion/data/models/promotion_single_model.dart'
    as single_model;

class PromotionState {
  final List<PromotionPlanResponse> plans;
  final bool loadingPromos;
  final List<PromotionResponse> allPromotions;
  final List<Select> promotionAgeRangesList;
  final PromotionResponse? promotion;
  final single_model.Data? singlePromotion;
  final String promotionCost;
  final String impression;
  final String newFollower;

  PromotionState({
    this.plans = const [],
    this.promotionAgeRangesList = const [],
    this.loadingPromos = false,
    this.promotion,
    this.singlePromotion,
    this.promotionCost = "",
    this.impression = "",
    this.newFollower = "",
    this.allPromotions = const [],
  });

  PromotionState copyWith({
    List<PromotionPlanResponse>? plans,
    bool? loadingPromos,
    PromotionResponse? promotion,
    single_model.Data? singlePromotion,
    List<PromotionResponse>? allPromotions,
    List<Select>? promotionAgeRangesList,
    String? promotionCost,
    String? impression,
    String? newFollower,
  }) {
    return PromotionState(
      loadingPromos: loadingPromos ?? this.loadingPromos,
      promotion: promotion ?? this.promotion,
      promotionCost: promotionCost ?? this.promotionCost,
      singlePromotion: singlePromotion ?? this.singlePromotion,
      impression: impression ?? this.impression,
      newFollower: newFollower ?? this.newFollower,
      allPromotions: allPromotions ?? this.allPromotions,
      promotionAgeRangesList:
          promotionAgeRangesList ?? this.promotionAgeRangesList,
      plans: plans ?? this.plans,
    );
  }
}
