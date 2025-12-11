import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/features/buyer_dispute/state/buyer_dispute_state.dart';

part 'buyer_dispute_notifier.g.dart';

@riverpod
class BuyerDispute extends _$BuyerDispute {
  @override
  BuyerDisputeState build() {
    return BuyerDisputeState.initial;
  }

  /// Helper used to reset everything in this form.
  void reset() {
    state = BuyerDisputeState.initial;
  }

  /// Controller function used to send the request to the server for posting this
  /// support ticket.
  Future<bool> sendDisputeTicket(String reason, String? details) async {
    // For now, just waste time.
    await Future.delayed(const Duration(milliseconds: 800));

    // For now, always return true.
    return true;
  }
}
