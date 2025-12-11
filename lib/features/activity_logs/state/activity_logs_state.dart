import 'package:flutter/cupertino.dart';
import 'package:wayagram/core/extensions/string_extension.dart';
import 'package:wayagram/features/activity_logs/data/model/account_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/cms_model.dart';
import 'package:wayagram/features/activity_logs/data/model/donation_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/group_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/login_history_model.dart';
import 'package:wayagram/features/activity_logs/data/model/page_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/payment_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/polls_activity_model.dart';
import 'package:wayagram/features/activity_logs/data/model/search_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/ugt_log_model.dart';
import 'package:wayagram/features/activity_logs/data/model/user_actions_model.dart';
import 'package:wayagram/features/activity_logs/data/model/user_interaction_model.dart';
import 'package:wayagram/features/activity_logs/data/model/visited_pages_model.dart';
import 'package:wayagram/features/activity_logs/data/model/wallet_activity_model.dart';

import '../data/model/event_log_model.dart';

enum FilterType {
  allTime._("All Time"),
  thisWeek._("This Week"),
  thisMonth._("This Month"),
  thisYear._("This Year");

  final String name;

  const FilterType._(this.name);
}

class ActivityLogsState {
  final TextEditingController title;
  List<LoginHistoryDocs> loginHistoryDocs;
  List<AccountActivityDocs> accountActivityDocs;
  List<AccountActivityDocs> accountActivityDocs1;
  List<CmsDocs> cmsDocs;
  List<CmsDocs> cmsDocs1;
  List<PaymentActivityDocs> paymentActivityDocs;
  List<PaymentActivityDocs> paymentActivityDocs1;
  List<SearchLogDocs> searchLogDocs;
  List<DonationDocs> donationDocs;
  List<WalletActivityDocs> walletActivityDocs;
  List<DonationDocs> donationDocs1;
  List<EventLogDocs> shopDocs;
  List<PageDocs> shopDocs1;
  List<PageDocs> walletDocs;
  List<PageDocs> walletDocs1;
  List<EventLogDocs> quotationDocs;
  List<PageDocs> quotationDocs1;
  List<UgtLogDocs> ugtLogDocs;

  final int? totalSize;
  final int? limit;
  final int? page;
  final int? nextPage;
  final int? totalPages;
  final bool hasNextPage;
  final bool? hasPreviousPage;

  List<PollsActivityDocs> pollDocs;
  List<PollsActivityDocs> pollDocs1;
  List<EventLogDocs> eventDocs;
  List<PageDocs> eventDocs1;
  List<PageDocs> pageDocs;
  List<PageDocs> pageDocs1;
  List<PageDocs> socialDocs;
  List<PageDocs> socialDocs1;
  List<GroupDocs> groupDocs;
  List<GroupDocs> groupDocs1;
  List<SearchLogDocs> searchLogDocs1;
  List<UserActionsDocs> userActionsDocs;
  List<UserActionsDocs> userActionsDocs1;
  List<UserInteractionDocs> userInteractionDocs;
  List<UserInteractionDocs> userInteractionDocs1;
  List<VisitedPagesDocs> visitedPagesDocs;
  List<VisitedPagesDocs> visitedPagesDocs1;
  VisitedPagesModel? visitedPagesModel;

  final bool isLoading;

  ActivityLogsState({
    TextEditingController? title,
    this.isLoading = false,
    this.loginHistoryDocs = const [],
    this.cmsDocs = const [],
    this.cmsDocs1 = const [],
    this.pollDocs = const [],
    this.pollDocs1 = const [],
    this.ugtLogDocs = const [],
    this.eventDocs = const [],
    this.eventDocs1 = const [],
    this.walletDocs = const [],
    this.walletDocs1 = const [],
    this.walletActivityDocs = const [],
    this.quotationDocs = const [],
    this.quotationDocs1 = const [],
    this.shopDocs = const [],
    this.shopDocs1 = const [],
    this.socialDocs = const [],
    this.socialDocs1 = const [],
    this.accountActivityDocs = const [],
    this.accountActivityDocs1 = const [],
    this.paymentActivityDocs = const [],
    this.paymentActivityDocs1 = const [],
    this.pageDocs = const [],
    this.pageDocs1 = const [],
    this.groupDocs = const [],
    this.groupDocs1 = const [],
    this.donationDocs = const [],
    this.donationDocs1 = const [],
    this.searchLogDocs = const [],
    this.searchLogDocs1 = const [],
    this.userActionsDocs = const [],
    this.userActionsDocs1 = const [],
    this.userInteractionDocs = const [],
    this.userInteractionDocs1 = const [],
    this.visitedPagesDocs = const [],
    this.visitedPagesDocs1 = const [],
    this.visitedPagesModel,
    this.totalSize,
    this.limit,
    this.page,
    this.totalPages,
    this.hasNextPage = false,
    this.hasPreviousPage,
    this.nextPage,
  }) : title = title ?? TextEditingController();

  ActivityLogsState copyWith({
    TextEditingController? title,
    List<LoginHistoryDocs>? loginHistoryDocs,
    List<UgtLogDocs>? ugtLogDocs,
    List<PageDocs>? walletDocs,
    List<EventLogDocs>? shopDocs,
    List<EventLogDocs>? quotationDocs,
    List<PageDocs>? quotationDocs1,
    List<PollsActivityDocs>? pollDocs,
    List<PollsActivityDocs>? pollDocs1,
    List<EventLogDocs>? eventDocs,
    List<PageDocs>? socialDocs,
    List<CmsDocs>? cmsDocs,
    List<CmsDocs>? cmsDocs1,
    List<DonationDocs>? donationDocs,
    List<WalletActivityDocs>? walletActivityDocs,
    List<DonationDocs>? donationDocs1,
    List<PageDocs>? pageDocs,
    List<PageDocs>? pageDocs1,
    List<GroupDocs>? groupDocs,
    List<AccountActivityDocs>? accountActivityDocs,
    List<PaymentActivityDocs>? paymentActivityDocs,
    List<SearchLogDocs>? searchLogDocs,
    List<UserActionsDocs>? userActionsDocs,
    List<UserInteractionDocs>? userInteractionDocs,
    List<VisitedPagesDocs>? visitedPagesDocs,
    VisitedPagesModel? visitedPagesModel,
    bool? isLoading,
    int? totalSize,
    int? limit,
    int? page,
    int? nextPage,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
  }) {
    return ActivityLogsState(
      title: title ?? this.title,
      loginHistoryDocs: loginHistoryDocs ?? this.loginHistoryDocs,
      cmsDocs: cmsDocs ?? this.cmsDocs,
      cmsDocs1: cmsDocs1 ?? this.cmsDocs1,
      quotationDocs: quotationDocs ?? this.quotationDocs,
      quotationDocs1: quotationDocs1 ?? this.quotationDocs1,
      pollDocs: pollDocs ?? this.pollDocs,
      pollDocs1: pollDocs1 ?? this.pollDocs1,
      walletDocs: walletDocs ?? this.walletDocs,
      socialDocs: socialDocs ?? this.socialDocs,
      shopDocs1: shopDocs1 ?? this.shopDocs1,
      shopDocs: shopDocs ?? this.shopDocs,
      groupDocs: groupDocs ?? this.groupDocs,
      eventDocs: eventDocs ?? this.eventDocs,
      ugtLogDocs: ugtLogDocs ?? this.ugtLogDocs,
      pageDocs: pageDocs ?? this.pageDocs,
      pageDocs1: pageDocs1 ?? this.pageDocs1,
      donationDocs: donationDocs ?? this.donationDocs,
      donationDocs1: donationDocs1 ?? this.donationDocs1,
      walletActivityDocs: walletActivityDocs ?? this.walletActivityDocs,
      accountActivityDocs: accountActivityDocs ?? this.accountActivityDocs,
      paymentActivityDocs: paymentActivityDocs ?? this.paymentActivityDocs,
      searchLogDocs: searchLogDocs ?? this.searchLogDocs,
      userActionsDocs: userActionsDocs ?? this.userActionsDocs,
      userInteractionDocs: userInteractionDocs ?? this.userInteractionDocs,
      visitedPagesDocs: visitedPagesDocs ?? this.visitedPagesDocs,
      visitedPagesModel: visitedPagesModel ?? this.visitedPagesModel,
    );
  }

  List<DonationDocs> filterDonationDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<DonationDocs> result = donationDocs;

    //? First, we want to only include things that have their start date before
    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      result = result.where((donation) {
        final timestamp = DateTime.parse(donation.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((donation) {
        final timestamp = DateTime.parse(donation.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((donation) {
        final timestamp = donation.createdAt!.formatDt2();
        final description = donation.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            description.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<WalletActivityDocs> filterWalletDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<WalletActivityDocs> result = walletActivityDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      //? First, we want to only include things that have their start date before

      result = result.where((wallet) {
        final timestamp = DateTime.parse(wallet.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((wallet) {
        final timestamp = DateTime.parse(wallet.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((wallet) {
        final timestamp = wallet.createdAt!.formatDt2();
        final description = wallet.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            description.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<GroupDocs> filterGroupDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<GroupDocs> result = groupDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      //? First, we want to only include things that have their start date before
      result = result.where((group) {
        final timestamp = DateTime.parse(group.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((group) {
        final timestamp = DateTime.parse(group.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((group) {
        final timestamp = group.createdAt!.formatDt2();
        final name = group.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<PageDocs> filterPageDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<PageDocs> result = pageDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }
      //? First, we want to only include things that have their start date before
      result = result.where((page) {
        final timestamp = DateTime.parse(page.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((page) {
        final timestamp = DateTime.parse(page.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((page) {
        final timestamp = page.createdAt!.formatDt2();
        final name = page.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<PollsActivityDocs> filterPollDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<PollsActivityDocs> result = pollDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }
      //? First, we want to only include things that have their start date before
      result = result.where((polls) {
        final timestamp = DateTime.parse(polls.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((polls) {
        final timestamp = DateTime.parse(polls.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((polls) {
        final timestamp = polls.createdAt!.formatDt2();
        final name = polls.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<AccountActivityDocs> filterAccountDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<AccountActivityDocs> result = accountActivityDocs;

    if (!filterWithQuery) {
      print("i am here 44");
      //? First, we want to only include things that have their start date before
      if (start == null || end == null) {
        return result.toList();
      }
      result = result.where((account) {
        final timestamp = DateTime.parse(account.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((account) {
        final timestamp = DateTime.parse(account.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      print("i am here");
      result = result.where((account) {
        final timestamp = account.createdAt!.formatDt2();
        return timestamp.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<EventLogDocs> filterEventDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<EventLogDocs> result = eventDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }
      //? First, we want to only include things that have their start date before
      result = result.where((account) {
        final timestamp = DateTime.parse(account.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((account) {
        final timestamp = DateTime.parse(account.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((account) {
        final timestamp = account.createdAt!.formatDt2();
        final name = account.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<UgtLogDocs> filterUgtDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<UgtLogDocs> result = ugtLogDocs;
    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      //? First, we want to only include things that have their start date before
      result = result.where((ugt) {
        final timestamp = DateTime.parse(ugt.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((ugt) {
        final timestamp = DateTime.parse(ugt.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((ugt) {
        final timestamp = ugt.createdAt!.formatDt2();
        final name = ugt.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<EventLogDocs> filterShopDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<EventLogDocs> result = shopDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      //? First, we want to only include things that have their start date before
      result = result.where((shop) {
        final timestamp = DateTime.parse(shop.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((shop) {
        final timestamp = DateTime.parse(shop.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((shop) {
        final timestamp = shop.createdAt!.formatDt2();
        final name = shop.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }

  List<EventLogDocs> filterQuotationDocs(
    bool filterWithQuery,
    DateTime? start,
    DateTime? end,
    String query,
  ) {
    Iterable<EventLogDocs> result = quotationDocs;

    if (!filterWithQuery) {
      if (start == null || end == null) {
        return result.toList();
      }

      //? First, we want to only include things that have their start date before
      result = result.where((quotation) {
        final timestamp = DateTime.parse(quotation.createdAt!);
        return !timestamp.isBefore(start);
      });

      //? Second, we want to only include things things that are on or before our
      //? end date.
      result = result.where((quotation) {
        final timestamp = DateTime.parse(quotation.createdAt!);
        return !timestamp.isAfter(end);
      });
    } else {
      result = result.where((quotation) {
        final timestamp = quotation.createdAt!.formatDt2();
        final name = quotation.description ?? "";

        return timestamp.toLowerCase().contains(query.toLowerCase()) ||
            name.toLowerCase().contains(query.toLowerCase());
      });
    }

    // Return this one.
    return result.toList();
  }
}
