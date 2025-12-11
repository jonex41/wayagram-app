import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayagram/assetsgen/assets.gen.dart';
import 'package:wayagram/core/components/waya_snackbar.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/service/api_service/request_model.dart';
import 'package:wayagram/core/theme/waya_colors.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/chat/state/conversation_state.dart';
import 'package:wayagram/features/event/bottom_sheets/share/social_share.dart';
import 'package:wayagram/features/event/data/model/event_setting_response.dart';
import 'package:wayagram/features/event/data/model/event_state.dart';
import 'package:wayagram/features/event/data/model/event_response_model.dart';
import 'package:wayagram/features/event/data/model/payout/payout.dart';
import 'package:wayagram/features/event/data/model/payout/payout_response_model.dart';
import 'package:wayagram/features/event/data/model/transaction_response_model.dart';
import 'package:wayagram/features/event/data/repo/event_repository.dart';
import 'package:wayagram/features/event/views/event_view.dart';
import 'package:wayagram/features/shop/data/model/shop_state.dart';
import 'package:wayagram/features/event/data/model/event_attendee_response_model.dart';
import 'package:wayagram/features/event/data/model/single_event_response_model.dart';
import 'package:wayagram/shared/components/pin_entry_bottom_sheet.dart';
import 'package:wayagram/shared/engagement/provider/event_engagement_monitor.dart';
import 'package:wayagram/shared/features/user/models/user_details_model.dart';

class EventVm extends StateNotifier<EventState> {
  final Ref ref;
  final WayaSecureDataSource _secureDataSource;
  final EventRepository _eventRepository;

  EventVm(this._secureDataSource, this._eventRepository, this.ref)
    : super(EventState());

  Future<void> getEvents() async {
    try {
      final _ = await _eventRepository.getEvents();
    } catch (_) {}
  }

  Future<void> joinedEvents() async {
    try {
      final userId = await _secureDataSource.getUserId();
      final response = await _eventRepository.eventsJoined(userId: userId!);

      if (response.success) {
        EventResponse eventResponse = EventResponse.fromJson(response.data);
        state = state.copyWith(joinedEvents: eventResponse.data.docs);
      }
    } catch (_) {}
  }

  Future<PaginatedResult<EventDoc>?> getEventWithStatus({
    required int page,
    int limit = 10,
  }) async {
    try {
      state = state.copyWith(isLoadingEventWithStatus: true);
      final response = await _eventRepository.getEventWithStatus(
        status: "upcoming",
        page: page,
        limit: limit,
      );

      List<EventDoc> upcoming = [];
      bool hasNextPage = false;
      if (response.success) {
        // final now = DateTime.now();
        EventResponse eventResponse = EventResponse.fromJson(response.data);
        upcoming = eventResponse.data.docs
            .where(
              (event) =>
                  event.privacyOption == 'public' &&
                  event.eventStatus != 'paused',
            )
            .toList();
        hasNextPage = eventResponse.data.hasNextPage;
        state = state.copyWith(upcomingEvents: upcoming);
      }

      return PaginatedResult(hasNextPage: hasNextPage, items: upcoming);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoadingEventWithStatus: false);
    }
  }

  void clearSelectedInvitee() {
    state = state.copyWith(invitees: []);
  }

  void updateSelectedInvitee({required UserDetailsModel invitee}) {
    List<UserDetailsModel> users = List.from(state.invitees);

    final selectedIndex = users.indexWhere((i) => i.id == invitee.id);

    if (selectedIndex != -1) {
      users.removeAt(selectedIndex);
    } else {
      users.add(invitee);
    }
    state = state.copyWith(invitees: users);
  }

  Future<EventDoc?> getSingleEvent(String id) async {
    final event = await fetchSingleEvent(id);

    //? If this is fine.
    state = state.copyWith(
      isUserEvent: event?.userId == ConversationState.self.id,
    );

    //? Return this.
    return event;
  }

  void clearSingle() {
    state = state.copyWith(singleEvent: null, isUserEvent: null, attendees: []);
  }

  Future<List<Payout>?> getEventPayouts({required String eventId}) async {
    try {
      final response = await _eventRepository.getPayouts(eventId);
      List<Payout> payout = [];
      if (response.success) {
        PayoutResponse payoutResponse = PayoutResponse.fromJson(response.data);

        payout = payoutResponse.data.docs;
      }
      return payout;
    } catch (_) {
      return null;
    }
  }

  Future<List<TransactionDoc>?> getEventTransactions({
    required String eventId,
  }) async {
    try {
      final response = await _eventRepository.getPayoutTransactions(eventId);
      List<TransactionDoc> transactions = [];
      if (response.success) {
        TransactionPayoutResponse payoutResponse =
            TransactionPayoutResponse.fromJson(response.data);

        transactions = payoutResponse.data.docs;
      }

      return transactions;
    } catch (_) {
      return null;
    }
  }

  Future<void> requestForEventPayout(BuildContext ctx, String eventId) async {
    try {
      state = state.copyWith(isLoading: true);
      final response = await _eventRepository.requestForEventPayout(eventId);
      state = state.copyWith(isLoading: false);
      WayaNav.goBack();
      if (response.success && ctx.mounted) {
        WayaNav.replaceNamed(WayaAppRoutes.getSingleEventDashboard(eventId));
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Payout request was sent successfully!'),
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

  Future<PaginatedResult<EventDoc>?> getUserEvents({required int page}) async {
    try {
      state = state.copyWith(isLoadingUserEvents: true);

      final userId = await _secureDataSource.getUserId();
      final response = await _eventRepository.getUserEvents(
        userId: userId!,
        page: page,
      );
      List<EventDoc> myEvents = [];
      bool hasNextPage = false;
      //final now = DateTime.now();
      if (response.success) {
        EventResponse eventResponse = EventResponse.fromJson(response.data);
        myEvents = [...eventResponse.data.docs];
        hasNextPage = eventResponse.data.hasNextPage;
        state = state.copyWith(myEvents: myEvents);
      }

      return PaginatedResult(hasNextPage: hasNextPage, items: myEvents);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoadingUserEvents: false);
    }
  }

  Future<void> inviteToEvent({
    required String eventTitle,
    required String eventId,
  }) async {
    try {
      if (state.invitees.isEmpty) {
        return WayaSnackBar.showToast("Kindly Select Invitees");
      }
      final String eventLink = WayaValueHelper.getShareableUrl(
        WayaAppRoutes.getEventDetailsScreen(eventId),
      );

      final response = await _eventRepository.inviteUsers(
        userIds: state.invitees.map((c) => c.id).toList(),
        eventLink: eventLink,
        eventTitle: eventTitle,
      );
      if (response.success) {
        WayaNav.goBack();
        WayaSnackBar.showToast("Invite Successfully Sent");
      }
    } catch (_) {}
  }

  Future<PaginatedResult<EventDoc>?> getJoinedEvents({
    required int page,
  }) async {
    try {
      // state = state.copyWith(isLoadingUserEvents: true);
      state = state.copyWith(isLoadingUserEvents: true);
      final response = await _eventRepository.eventsJoined(
        userId: ConversationState.self.id,
        page: page,
      );
      print("response joined events ${response.data}");
      List<EventDoc> myEvents = [];
      bool hasNextPage = false;
      if (response.success) {
        final doeecs = (response.data["data"]['docs'] as List)
            .map((d) => EventDoc.fromJson(d['eventDetails']))
            .toList();
        myEvents = doeecs;
        state = state.copyWith(
          joinedEvents: doeecs,
          isLoadingUserEvents: false,
        );
        print("response joined events ${myEvents.length}");

        hasNextPage = response.data["data"]['hasNextPage'];
      }

      return PaginatedResult(hasNextPage: hasNextPage, items: myEvents);
    } catch (_) {
      return null;
    } finally {
      // state = state.copyWith(isLoadingUserEvents: false);
    }
  }

  Future<void> joinEvent({
    required String eventId,
    required BuildContext context,
    required EventDoc event,
  }) async {
    try {
      state = state.copyWith(isJoiningEvent: true);
      final userId = await _secureDataSource.getUserId();

      if (context.mounted) {
        WayaRequestResponse response;
        if (event.eventType.toLowerCase() == "paid") {
          final result = await WayaUtils.showModalSheet(
            context,
            child: PinEntryBottomSheet(),
          );

          ///
          if (result == true && context.mounted) {
            response = await _eventRepository.joinEvent(
              userId: userId!,
              eventId: eventId,
            );
          }
        } else {
          response = await _eventRepository.joinEvent(
            userId: userId!,
            eventId: eventId,
          );
          final provider = ref.read(eventEngagementProvider.notifier);

          if (response.success && context.mounted) {
            provider.addLocation(event.location, EventPoint.joinEvent.value);
            provider.addEventType(event.eventType, EventPoint.joinEvent.value);
            await getAttendees(page: 1);
            WayaNav.goBack();

            if (context.mounted) {
              WayaUtils.showNotice(
                context: context,
                secondButtonText: 'Explore more events',
                icon: Image.asset(
                  WayaAssets.images.createEventSuccess.path,
                  scale: 1.5,
                ),
                onPress: () => WayaNav.goBack(),
                buttonText: 'View Event Details',
                title: "You've successfully joined the event",
                message:
                    'Your spot is confirmed. Stay tuned for updates and get ready for an amazing experience',
                onCancel: () => WayaNav.toNamed(EventView.route),
              );
            }
          } else if (response.data['responseCode'] == 1806) {
            WayaSnackBar.showToast(
              'Only the organizer follower can join this event',
            );
          } else {
            WayaNav.goBack();
            String? message = response.data['message'];
            WayaSnackBar.showToast(
              message ?? 'Something is wrong. Try again later',
            );
          }
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isJoiningEvent: false);
    }
  }

  Future<void> reportEvent({
    required String eventId,
    required String reason,
    String? comment,
    required BuildContext context,
  }) async {
    try {
      state = state.copyWith(isReportingEvent: true);
      final userId = await _secureDataSource.getUserId();
      final response = await _eventRepository.reportEvent(
        userId: userId!,
        eventId: eventId,
        reason: reason,
      );

      if (response.success && context.mounted) {
        // show success modal
        WayaNav.goBack();
        // WayaNav.goBack();

        if (context.mounted) {
          await WayaUtils.showNotice(
            context: context,
            title: "Thank you for reporting",
            onPress: () => WayaNav.replaceNamed(EventView.route),
            icon: Image.asset(WayaAssets.images.eCheckEvent.path, scale: 1.5),
            message:
                'Your report has been submitted. Our team will review the issue and take appropriate action.',
            buttonText: 'Go to Event Page',
          );
        }
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isReportingEvent: false);
    }
  }

  Future<void> updateEventSettings({
    required bool letEveryoneJoin,
    required bool approveJoinRequest,
  }) async {
    try {
      await _eventRepository.updateEventSettings(
        letEveryoneJoin: letEveryoneJoin,
        approveJoinRequest: approveJoinRequest,
      );
    } catch (_) {}
  }

  /// Helper function used to retrieve all of the details of just one conversation.
  Future<EventSettingResponse?> getEventSettings() async {
    final response = await _eventRepository.getEventSettings();

    //? This is fine.
    if (response.success) {
      return EventSettingResponse.fromJson(response.data['data']);
    }

    //? Return null if empty
    return null;
  }

  Future<PaginatedResult?> getAttendees({required int page, String? id}) async {
    try {
      state = state.copyWith(isLoadingAttendees: true);
      final userId = await _secureDataSource.getUserId();
      state = state.copyWith(userId: userId);
      final response = await _eventRepository.joinedUsers(
        id: id ?? state.singleEvent!.id,
        page: page,
      );
      List<Doc> attendees = [];
      bool hasNextPage = false;

      //? This is fine.
      if (response.success) {
        AttendeeResponse attendeeResponse = AttendeeResponse.fromJson(
          response.data,
        );
        attendees = attendeeResponse.data.docs;
        hasNextPage = attendeeResponse.data.hasNextPage;
        state = state.copyWith(attendees: attendees, isLoadingAttendees: false);
      }

      //? This is fine.
      return PaginatedResult(hasNextPage: hasNextPage, items: attendees);
    } catch (_) {
      return null;
    } finally {
      state = state.copyWith(isLoadingAttendees: false);
    }
  }

  Future<PaginatedResult?> getAttendeesAwaitingApproval({
    required int page,
    String? id,
  }) async {
    try {
      state = state.copyWith(isLoadingAttendees: true);
      final userId = await _secureDataSource.getUserId();
      state = state.copyWith(userId: userId);
      final response = await _eventRepository.pendingApprovals(
        id: id ?? state.singleEvent!.id,
        page: page,
      );
      List<Doc> attendees = [];
      bool hasNextPage = false;

      //? This is fine.
      if (response.success) {
        AttendeeResponse attendeeResponse = AttendeeResponse.fromJson(
          response.data,
        );
        attendees = attendeeResponse.data.docs;
        hasNextPage = attendeeResponse.data.hasNextPage;
        state = state.copyWith(attendees: attendees, isLoadingAttendees: false);
      }

      //? This is fine.
      return PaginatedResult(hasNextPage: hasNextPage, items: attendees);
    } catch (e) {
      print("object error $e");
      return null;
    } finally {
      state = state.copyWith(isLoadingAttendees: false);
    }
  }

  Future<void> updateApproval({
    required String userId,
    required String eventId,
    required String status,
  }) async {
    try {
      final response = await _eventRepository.updateApprovalStatus(
        userId: userId,
        eventId: eventId,
        status: status,
      );

      if (response.success) {
        await getAttendeesAwaitingApproval(page: 1);
        WayaSnackBar.showToast("Request successfully ${status}ed");
      }
    } catch (_) {}
  }

  Future<EventDoc?> fetchSingleEvent(String id) async {
    try {
      state = state.copyWith(isLoadingSingleEvent: true);
      final response = await _eventRepository.getSingleEvent(id);

      if (response.success) {
        SingleEventResponse eventResponse = SingleEventResponse.fromJson(
          response.data,
        );
        state = state.copyWith(singleEvent: eventResponse.data);
        return eventResponse.data;
      }
    } catch (_) {
    } finally {
      state = state.copyWith(isLoadingSingleEvent: false);
    }

    return null;
  }

  Future<void> shareEvent({
    required BuildContext context,
    required String shareUrl,
  }) async {
    if (context.mounted) {
      await WayaUtils.showModalSheet(
        context,
        child: ShareSheet(shareUrl: shareUrl),
      );
    }
  }
}

final eventVmProvider = StateNotifierProvider<EventVm, EventState>((ref) {
  final eventRepo = ref.watch(eventRepositoryProvider);
  return EventVm(WayaSecureDataSource(), eventRepo, ref);
});
