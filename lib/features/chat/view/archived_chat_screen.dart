import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/features/chat/vm/conversation_vm.dart';
import 'package:wayagram/features/chat/widget/conversation.dart';
import 'package:wayagram/features/chat/widget/search_conversation.dart';
import 'package:wayagram/shared/features/chat/widget/empty_conversation.dart';

class ArchivedChatsScreen extends ConsumerWidget {
  static const route = "/chats/archived";

  const ArchivedChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(conversationProvider.notifier);
    final state = ref.watch(conversationProvider);

    return PopScope(
      onPopInvokedWithResult: (isPopped, _) {
        //? We are no longer in archived.
        if (!isPopped) return;
        notifier.setArchived(false);
        notifier.dismissOverlay();
      },
      child: WayaScaffold(
        title: "Archived Chats",
        isLoading: false,
        isScrollable: true,
        padding: EdgeInsets.zero,
        onRefresh: () async {
          notifier.dismissOverlay();
          await notifier.getArchivedChats(false);
        },
        resizeToAvoidBottomInset: true,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //? First, the search bar for the chats.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchConversationWidget(
                onTextChange: (value) {
                  notifier.setFilter(value);
                },
                isArchived: true,
              ),
            ),
            const Gap(10),
            if (state.archivedResults.isEmpty && state.hasLoadedArchived) ...[
              Gap(160.h),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  child: EmptyConversationsWidget(),
                ),
              ),
              Gap(60.h),
            ] else
              ...List.generate(
                state.archivedResults.length,
                (index) => ConversationWidget(
                  index: index,
                  chatId: state.archivedResults[index].id,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
