import 'package:wayagram/core/data/model/model.dart';
import 'package:wayagram/features/auth/add_business_account/vm/add_business_account_vm.dart';
import 'package:wayagram/features/donation/model/all_donation_model.dart';
import 'package:wayagram/features/donation/model/applied_donation_model.dart';
import 'package:wayagram/features/donation/model/create_donation_response.dart';
import 'package:wayagram/features/donation/model/my_donation_model.dart';
import 'package:wayagram/features/donation/model/rejected_donation_model.dart';

class DonationState {
  final String title;
  final String description;
  final String solution;
  final String statement;
  final String targetAmount;
  final String amount;
  final String minimumDonationAmount;
  final String details;
  final List<DocType> donationImage;
  final List<String>? selectedCategoryId;
  final List<String> selected;
  final List<MyDonationDocs> singleDonationDocs;
  final List<MyDonationDocs> closedDonations;
  final List<MyDonationDocs> donationPayout;
  final String category;
  final String organizerId;
  final String categoryName;
  final String? kycStatus;
  final String kycMessage;
  final String commission;
  final String privacyOption;
  final Object? accountType;
  final String startDate;
  final String daysLeft;
  
  final String endDate;
  final String startDateString;
  final String endDateString;
  final String donationTitle;
  final String donationCount;
  final String donationDescription;
  final String donationSolution;
  final String donationImpact;
  final String donationTargetAmount;
  final String donationShowRaised;
  final String donationAmountRaised;
  final String donationMinimumDonationAmount;
  final String donationImageUrl;
  final String donationId;
  final String donationPrivacy;
  final CreateDonationResponse? createDonationResponse;
  List<AllDonationDocs>? allDonationDocs;
  List<AppliedDonationDocs>? appliedDonationDocs;
  List<MyDonationDocs> myDonationDocs;
  List<MyDonationDocs> myLiveDonationDocs;
  List<MyDonationDocs>? approvedDonations;
  List<MyDonationDocs> pendingDonations;
  List<RejectedDonationDocs> rejectedDonations;
  final List<Select> categories;

  final bool isLoading;
  final bool isAgreeToTerm;
  final bool showAmountRaised;
  final bool showNumberOfDonors;

  DonationState({
    String? title,
    String? description,
    String? solution,
    String? statement,
    String? amount,
   
    String? targetAmount,
    String? minimumDonationAmount,
    String? details,
   
    this.allDonationDocs = const [],
    this.pendingDonations = const [],
    this.appliedDonationDocs = const [],
    this.myDonationDocs = const [],
    this.myLiveDonationDocs = const [],
    this.selectedCategoryId = const [],
    this.selected = const [],
    this.donationPayout = const [],
    this.approvedDonations = const [],
    this.rejectedDonations = const [],
    this.donationImage = const [],
    this.closedDonations = const [],
    this.categories = const [],
    this.singleDonationDocs = const [],
    this.startDate = '',
    this.commission = '',
    this.category = '',
    this.categoryName = '',
    this.accountType,
    this.kycStatus = '',
    this.organizerId = '',
    this.kycMessage = '',
    this.privacyOption = '',
    this.endDate = '',
    this.startDateString = '',
    this.endDateString = '',
    this.daysLeft = '',
    this.isLoading = false,
    this.isAgreeToTerm = false,
    this.showAmountRaised = false,
    this.showNumberOfDonors = false,
    this.createDonationResponse,
    this.donationTitle = '',
    this.donationCount = '',
    this.donationDescription = '',
    this.donationSolution = '',
    this.donationImpact = '',
    this.donationTargetAmount = '',
    this.donationShowRaised = '',
    this.donationImageUrl = '',
    this.donationId = '',
    this.donationPrivacy = '',
    this.donationAmountRaised = '',
    this.donationMinimumDonationAmount = '',
  })  : title = title ?? '',
        description = description ?? '',
        solution = solution ?? '',
        statement = statement ?? '',
        targetAmount = targetAmount ?? '',
        amount = amount ?? '',
        minimumDonationAmount = minimumDonationAmount ?? '',
        details = details ?? '';

  DonationState copyWith({
    String? title,
    String? description,
    String? solution,
    String? statement,
    String? amount,
    String? targetAmount,
    String? organizerId,
    String? minimumDonationAmount,
    String? details,
    List<MyDonationDocs>? pendingDonations,
    List<Select>? categories,
    List<String>? selectedCategoryId,
    List<String>? selected,
    List<AllDonationDocs>? allDonationDocs,
    List<AppliedDonationDocs>? appliedDonationDocs,
    List<MyDonationDocs>? myDonationDocs,
    List<MyDonationDocs>? myLiveDonationDocs,
    List<MyDonationDocs>? donationPayout,
    List<MyDonationDocs>? singleDonationDocs,
    List<MyDonationDocs>? approvedDonations,
    List<MyDonationDocs>? closedDonations,
    List<RejectedDonationDocs>? rejectedDonations,
    List<DocType>? donationImage,
    String? daysLeft,
    String? donationTitle,
    String? donationImageUrl,
    String? donationPrivacy,
    String? donationId,
    String? donationCount,
    String? donationDescription,
    String? donationSolution,
    String? donationImpact,
    String? donationTargetAmount,
    String? donationShowRaised,
    String? donationAmountRaised,
    String? donationMinimumDonationAmount,
    String? privacyOption,
    String? category,
    String? categoryName,
    String? startDate,
    String? endDate,
    String? commission,
    String? startDateString,
    String? kycStatus,
    String? kycMessage,
    String? accountType,
    String? endDateString,
    bool? isLoading,
    bool? isPublic,
    bool? isPrivate,
    bool? isAgreeToTerm,
    bool? showAmountRaised,
    bool? showNumberOfDonors,
    CreateDonationResponse? createDonationResponse,
  }) {
    return DonationState(
      title: title ?? this.title,
      description: description ?? this.description,
      solution: solution ?? this.solution,
      statement: statement ?? this.statement,
      amount: amount ?? this.amount,
      kycStatus: kycStatus ?? this.kycStatus,
      donationTitle: donationTitle ?? this.donationTitle,
      donationPrivacy: donationPrivacy ?? this.donationPrivacy,
      donationCount: donationCount ?? this.donationCount,
      organizerId: organizerId ?? this.organizerId,
      donationDescription: donationDescription ?? this.donationDescription,
      donationAmountRaised: donationAmountRaised ?? this.donationAmountRaised,
      donationImpact: donationImpact ?? this.donationImpact,
      donationMinimumDonationAmount:
          donationMinimumDonationAmount ?? this.donationMinimumDonationAmount,
      donationShowRaised: donationShowRaised ?? this.donationShowRaised,
      donationSolution: donationSolution ?? this.donationSolution,
      donationImageUrl: donationImageUrl ?? this.donationImageUrl,
      donationTargetAmount: donationTargetAmount ?? this.donationTargetAmount,
      donationId: donationId ?? this.donationId,
      kycMessage: kycMessage ?? this.kycMessage,
      donationPayout: donationPayout ?? this.donationPayout,
      targetAmount: targetAmount ?? this.targetAmount,
      minimumDonationAmount:
          minimumDonationAmount ?? this.minimumDonationAmount,
      details: details ?? this.details,
      donationImage: donationImage ?? this.donationImage,
      category: category ?? this.category,
      categoryName: categoryName ?? this.categoryName,
      categories: categories ?? this.categories,
      selected: selected ?? this.selected,
      daysLeft: daysLeft ?? this.daysLeft,
      singleDonationDocs: singleDonationDocs ?? this.singleDonationDocs,
      privacyOption: privacyOption ?? this.privacyOption,
      accountType: accountType ?? this.accountType,
      startDate: startDate ?? this.startDate,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      endDate: endDate ?? this.endDate,
      commission: commission ?? this.commission,
      startDateString: startDateString ?? this.startDateString,
      endDateString: endDateString ?? this.endDateString,
      isLoading: isLoading ?? this.isLoading,
      isAgreeToTerm: isAgreeToTerm ?? this.isAgreeToTerm,
      showAmountRaised: showAmountRaised ?? this.showAmountRaised,
      showNumberOfDonors: showNumberOfDonors ?? this.showNumberOfDonors,
      allDonationDocs: allDonationDocs ?? this.allDonationDocs,
      pendingDonations: pendingDonations ?? this.pendingDonations,
      closedDonations: closedDonations ?? this.closedDonations,
      appliedDonationDocs: appliedDonationDocs ?? this.appliedDonationDocs,
      myDonationDocs: myDonationDocs ?? this.myDonationDocs,
      myLiveDonationDocs: myLiveDonationDocs ?? this.myLiveDonationDocs,
      approvedDonations: approvedDonations ?? this.approvedDonations,
      rejectedDonations: rejectedDonations ?? this.rejectedDonations,
      createDonationResponse:
          createDonationResponse ?? this.createDonationResponse,
    );
  }
}
