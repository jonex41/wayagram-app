import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/controller/preloader.dart';
import 'package:wayagram/features/explore/state/social_notification.dart';
import 'package:wayagram/features/general_settings/notifications/repo/notification_repository.dart';
import 'package:wayagram/features/notifications/models/default.dart';
import 'package:wayagram/features/notifications/models/notification_response.dart';

part 'social_notifications.g.dart';

@riverpod
class SocialNotification extends _$SocialNotification {
  late final NotificationRepository _repo;

  @override
  SocialNotificationState build() {
    _repo = ref.read(notificationRepositoryProvider);
    return SocialNotificationState.initial;
  }

  // Used to retrieve the notification state.
  SocialNotificationState get currentState {
    return state;
  }

  /// Helper function used to update the filters on this notification object.
  void setFilters(SocialNotificationFilters value) {
    state = state.copyWith(filters: value);
  }

  /// Helper function used to clear any filters on this notification view model.
  void clearFilters() {
    state = state.copyWith(filters: SocialNotificationFilters.initial);
  }

  /// Helper function used to set the search query.
  void setSearchQuery(String value) {
    state = state.copyWith(searchQuery: value.trim().toLowerCase());
  }

  /// Helper function used to get all notifications.
  Future<List<NotificationModel>> getUserNotifications(
      [bool reset = true]) async {
    final result = <NotificationModel>[];

    //? First, notify this guy that we are loading.
    WayaPreloaderController.instance.show();

    //? Set the page.
    if (reset) {
      state = state.copyWith(page: 1);
    }

    //? Now, try to get the notifications and fall back when failed.
    try {
      final response = await _repo.getUserNotifications(state.page);

      //? If this has passed the first page, we should add more notifications.
      if (state.page > 1) {
        result.addAll(state.notifications);
      }

      //? If this went well...
      if (response.success) {
        final data = NotificationResponseModel.fromJson(response.data['data']);
        result.addAll(
          data.docs.where(
            (e) => ![
              NotificationMessageType.creditAlert,
              NotificationMessageType.debitAlert,
              NotificationMessageType.donation,
              NotificationMessageType.uncategorized,
              NotificationMessageType.disputeNotification,
              NotificationMessageType.supportNotification,
              NotificationMessageType.getQuotation,
            ].contains(e.messageType),
          ),
        );

        //? Notify our listeners that the game has been switched up.
        state = state.copyWith(
          notifications: result,
          page: data.nextPage,
        );
      }

      //? Since it failed, we should probably do failure cleanups in the future.
      else {
        //? Notify our listeners that the game has been switched up.
        state = state.copyWith(
          notifications: result,
        );
      }
    } catch (_) {}

    //? Now hide the preloader.
    WayaPreloaderController.instance.hide();

    // Return this.
    return result;
  }
}
