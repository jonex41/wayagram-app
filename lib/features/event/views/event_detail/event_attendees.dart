import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wayagram/core/theme/extension/padding_extension.dart';
import 'package:wayagram/features/event/data/model/event_attendee_response_model.dart';
import 'package:wayagram/features/event/vm/event_vm.dart';
import 'package:wayagram/features/explore/search/widgets/user_widget.dart';
import 'package:wayagram/shared/paginated_data/paginated_data_view.dart';

class EventAttendees extends ConsumerStatefulWidget {
  final String eventId;
  const EventAttendees({super.key, required this.eventId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _EventAttendeesState();
}

class _EventAttendeesState extends ConsumerState<EventAttendees> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PaginatedDataView(
        loadingState: SizedBox(
          height: context.height * 0.2,
          child: const Center(child: CircularProgressIndicator()),
        ),
        emptyState: SizedBox(
          height: context.height * 0.2,
          child: Center(child: Text("No registered attendee for this event")),
        ),
        fetchData: ref.read(eventVmProvider.notifier).getAttendees,
        result: (data, scroll) {
          if (data.isEmpty) {
            return SizedBox(
              height: context.height * 0.2,
              child: Center(child: Text("")),
            );
          }
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: data.length,
            itemBuilder: (context, index) {
              print("sssssssssss    ${data[index].runtimeType}");
              return data[index].runtimeType is Doc
                  ? const SizedBox()
                  : FollowUserWidget(userId: data[index].userId);
            },
          );
        },
      ),
    );
  }
}
