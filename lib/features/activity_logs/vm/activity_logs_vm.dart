import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/core/service/logger_service.dart';
import 'package:wayagram/features/activity_logs/data/model/cms_model.dart';
import 'package:wayagram/features/activity_logs/data/model/donation_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/event_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/group_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/page_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/polls_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/ugt_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/user_interaction_model.dart';
import 'package:wayagram/features/activity_logs/data/model/wallet_activity_model.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';

import '../data/model/account_activity_model.dart';
import '../data/model/payment_activity_model.dart';
import '../data/model/search_log_model.dart';
import '../data/model/user_actions_model.dart';
import '../data/model/visited_pages_model.dart';
import '../data/repo/logs_and_audit_repository.dart';
import '../state/activity_logs_state.dart';

class ActivityLogsVm extends StateNotifier<ActivityLogsState> {
  final Ref ref;
  final ActivityLogsRepository _activityLogsRepository;

  final _logger = getLogger('ActivityLogsVm');
  ActivityLogsVm(this._activityLogsRepository, this.ref)
    : super(ActivityLogsState());

  Future<void> getPageActivityLogs(int page) async {
    try {
      // API call
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getPageLogs(page);
      state = state.copyWith(isLoading: false);

      if (response.success) {
        PageActivityModel responseModel = PageActivityModel.fromJson(
          response.data,
        );
        state = state.copyWith(pageDocs: responseModel.data?.docs);
      } else {}
    } catch (e) {
      debugPrint(e.toString());
    } finally {}
  }

  /* Future<PaginatedResult<AccountActivityDocs>?> getAccountActivity({required int page}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getAccountActivity(page);
      List<AccountActivityDocs>? fetchAccountActivityHistoryDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        AccountActivityModel responseModel = AccountActivityModel.fromJson(response.data);
        fetchAccountActivityHistoryDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(accountActivityDocs: fetchAccountActivityHistoryDocs);

      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchAccountActivityHistoryDocs!);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }
*/
  Future<PaginatedResult<AccountActivityDocs>?> getAccountLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getAccountActivity(page);
      List<AccountActivityDocs>? fetchAccountDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        AccountActivityModel responseModel = AccountActivityModel.fromJson(
          response.data,
        );
        fetchAccountDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchAccountDocs.addAll(state.accountActivityDocs);
        }

        state = state.copyWith(
          accountActivityDocs: fetchAccountDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchAccountDocs,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<DonationDocs>?> getDonationLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getDonationLogs(page);
      List<DonationDocs>? fetchDonationDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        DonationActivityModel responseModel = DonationActivityModel.fromJson(
          response.data,
        );
        fetchDonationDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchDonationDocs.addAll(state.donationDocs);
        }

        state = state.copyWith(
          donationDocs: fetchDonationDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchDonationDocs,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<WalletActivityDocs>?> getWalletLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getWalletLogs(page);
      List<WalletActivityDocs>? fetchWalletDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        WalletActivityModel responseModel = WalletActivityModel.fromJson(
          response.data,
        );
        fetchWalletDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchWalletDocs.addAll(state.walletActivityDocs);
        }

        state = state.copyWith(
          walletActivityDocs: fetchWalletDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchWalletDocs);
    } catch (e) {
      print("AN error occurred ${e.toString()}");
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<GroupDocs>?> getGroupLogs({required int page}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getGroupLogs(page);
      List<GroupDocs>? fetchGroupDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        GroupActivityModel responseModel = GroupActivityModel.fromJson(
          response.data,
        );
        fetchGroupDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchGroupDocs.addAll(state.groupDocs);
        }

        state = state.copyWith(
          groupDocs: fetchGroupDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchGroupDocs);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<UgtLogDocs>?> getUgtLogs({required int page}) async {
    try {
      final response = await _activityLogsRepository.getUgtLogs(1);
      print("i am here log response ${response.message}");
    } catch (e) {
      print("rererr $e");
    }
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getUgtLogs(1);

      List<UgtLogDocs>? fetchUgtDocs = [];

      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      // print("hello 1 ${response}");
      if (response.success) {
        UgtLogModel responseModel = UgtLogModel.fromJson(response.data);
        fetchUgtDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchUgtDocs.addAll(state.ugtLogDocs);
        }

        state = state.copyWith(
          ugtLogDocs: fetchUgtDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        print('unkown ${response.message}');
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchUgtDocs);
    } catch (e) {
      print("hello ${e.toString()}");
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<PageDocs>?> getPageLogs({required int page}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getPageLogs(page);
      List<PageDocs>? fetchPageDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        PageActivityModel responseModel = PageActivityModel.fromJson(
          response.data,
        );
        fetchPageDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchPageDocs.addAll(state.pageDocs);
        }

        state = state.copyWith(
          pageDocs: fetchPageDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchPageDocs);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<PollsActivityDocs>?> getPollsLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getPollLogs(page);
      List<PollsActivityDocs>? fetchPollDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        PollsActivityModel responseModel = PollsActivityModel.fromJson(
          response.data,
        );
        fetchPollDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchPollDocs.addAll(state.pollDocs);
        }

        state = state.copyWith(
          pollDocs: fetchPollDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchPollDocs);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<PageDocs>?> getSocialLogs({required int page}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getSocialLogs(page);
      List<PageDocs>? fetchSocialDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        PageActivityModel responseModel = PageActivityModel.fromJson(
          response.data,
        );
        fetchSocialDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(socialDocs: fetchSocialDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchSocialDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<EventLogDocs>?> getEventLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getEventLogs(page);
      List<EventLogDocs>? fetchEventDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        EventLogModel responseModel = EventLogModel.fromJson(response.data);
        fetchEventDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;

        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchEventDocs.addAll(state.eventDocs);
        }

        state = state.copyWith(
          eventDocs: fetchEventDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchEventDocs);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<EventLogDocs>?> getShopLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getShopLogs(page);
      List<EventLogDocs>? fetchEventDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        print("Success ${response.data}");
        EventLogModel responseModel = EventLogModel.fromJson(response.data);
        print("fetchEventDocs 0 length ${responseModel.data?.docs?.length}");
        fetchEventDocs = (responseModel.data?.docs ?? [])
          ..sort((a, b) => b.createdTime.compareTo(a.createdTime));
        hasNextPage = responseModel.data?.hasNextPage;
        print("fetchEventDocs 1 length ${fetchEventDocs.length}");
        //? If the previous page had a next page, offload them onto this place.
        if (state.hasNextPage) {
          fetchEventDocs.addAll(state.eventDocs);
        }

        print("fetchEventDocs 2 length ${fetchEventDocs.length}");

        state = state.copyWith(
          shopDocs: fetchEventDocs,
          totalSize: int.tryParse('${responseModel.data?.totalDocs}'),
          totalPages: int.tryParse('${responseModel.data?.totalDocs}') ?? 1,
          hasNextPage: responseModel.data?.hasNextPage,
          page: int.tryParse('${responseModel.data?.page}'),
          nextPage: int.tryParse('${responseModel.data?.nextPage}') ?? 1,
          isLoading: true,
        );
        print("fetchEventDocs 2 length ${state.shopDocs.length}");
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchEventDocs);
    } catch (e) {
      print("AN error occurred ${e.toString()}");
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<EventLogDocs>?> getQuotationLogs({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getQuotationLogs(page);
      List<EventLogDocs>? fetchQuotationDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        EventLogModel responseModel = EventLogModel.fromJson(response.data);
        fetchQuotationDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(quotationDocs: fetchQuotationDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchQuotationDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<VisitedPagesDocs>?> getVisitedPages({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getVisitedPages(page);
      List<VisitedPagesDocs>? fetchVisitedPagesDocs = [];

      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        VisitedPagesModel responseModel = VisitedPagesModel.fromJson(
          response.data,
        );
        fetchVisitedPagesDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(visitedPagesDocs: fetchVisitedPagesDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchVisitedPagesDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<CmsDocs>?> getCmsClicks({required int page}) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getCMSClicks(page);
      List<CmsDocs>? fetchCmsDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        CmsModel responseModel = CmsModel.fromJson(response.data);
        fetchCmsDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(cmsDocs: fetchCmsDocs);
        state = state.copyWith(
          cmsDocs: responseModel.data?.docs,
          cmsDocs1: responseModel.data?.docs,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(hasNextPage: hasNextPage!, items: fetchCmsDocs!);
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<UserActionsDocs>?> getUserAction({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getUserActions(page);
      List<UserActionsDocs>? fetchUserActionDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        UserActionsModel responseModel = UserActionsModel.fromJson(
          response.data,
        );
        fetchUserActionDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(userActionsDocs: fetchUserActionDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchUserActionDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<PaymentActivityDocs>?> getPaymentActivity({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getPaymentActivity(page);
      List<PaymentActivityDocs>? fetchPaymentActivityDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        PaymentActivityModel responseModel = PaymentActivityModel.fromJson(
          response.data,
        );
        fetchPaymentActivityDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(paymentActivityDocs: fetchPaymentActivityDocs);
        state = state.copyWith(paymentActivityDocs: responseModel.data?.docs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchPaymentActivityDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<UserInteractionDocs>?> getUserInteraction({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getUserInteractions(page);
      List<UserInteractionDocs>? fetchUserInteractionDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        UserInteractionModel responseModel = UserInteractionModel.fromJson(
          response.data,
        );
        fetchUserInteractionDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(userInteractionDocs: fetchUserInteractionDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchUserInteractionDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }

  Future<PaginatedResult<SearchLogDocs>?> getSearchLog({
    required int page,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _activityLogsRepository.getSearchLogs(page);
      List<SearchLogDocs>? fetchSearchLogsDocs = [];
      bool? hasNextPage = false;
      state = state.copyWith(isLoading: false);
      if (response.success) {
        SearchLogModel responseModel = SearchLogModel.fromJson(response.data);
        fetchSearchLogsDocs = responseModel.data?.docs;
        hasNextPage = responseModel.data?.hasNextPage;
        state = state.copyWith(searchLogDocs: fetchSearchLogsDocs);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return PaginatedResult(
        hasNextPage: hasNextPage!,
        items: fetchSearchLogsDocs!,
      );
    } catch (e) {
      _logger.e(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
    return null;
  }
}

final activityLogsVmProvider =
    StateNotifierProvider<ActivityLogsVm, ActivityLogsState>((ref) {
      final repository = ref.watch(activityLogsRepositoryProvider);
      return ActivityLogsVm(repository, ref);
    });
