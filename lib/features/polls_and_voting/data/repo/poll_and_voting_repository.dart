import 'package:wayagram/core/service/api_service/api_service.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/transaction_pin/data/model/wallet_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/core/service/repos/base_repository_riverpod.dart';

part 'poll_and_voting_repository.g.dart';

class PollAndVotingRepository extends BaseRepositoryRiverpod {
  static const serviceUrl = "wayagram-products/api/v1";
  static const accountServiceUrl = WayaServiceUri.account;
  static const walletServiceUrl = WayaServiceUri.wallet;

  PollAndVotingRepository(super.ref);

  Future<WayaRequestResponse> createPoll(dynamic data) {
    return post('$serviceUrl/client/polls', data, formdata: true);
  }

  Future<WayaRequestResponse> getAccountType() async {
    return get('$accountServiceUrl/client/account-types');
  }

  Future<WayaRequestResponse> requestSettlement(String pollId) {
    final payload = {"pollId": pollId};
    return post('$serviceUrl/client/polls/request/payouts', payload);
  }

  Future<WayaRequestResponse> getPollUserInvitation() {
    return get("$serviceUrl/client/polls/user/invitations");
  }

  Future<WayaRequestResponse> getPollAllUserInvitation(String pollId) {
    print("$serviceUrl/client/polls/all/invitations?pollId=$pollId");
    return get("$serviceUrl/client/polls/all/invitations?pollId=$pollId");
  }

  Future<WayaRequestResponse> inviteUserToPoll(
    String role,
    String pollId,
    String memberId,
  ) {
    final payload = {"pollId": pollId, "userId": memberId};

    ///client/polls/user/invite

    return post("$serviceUrl/client/polls/user/invite", payload);
  }

  Future<WayaRequestResponse> getAllRequestPayout(int page, [int limit = 15]) {
    return get("$serviceUrl/client/polls/all/payouts?limit=$limit&page=$page");
  }

  Future<WayaRequestResponse> castVote(
    dynamic amountPaid,
    String qty,
    String choiceId,
    String pollId,
  ) {
    final payload = {
      "choiceSelections": [
        {"choiceId": choiceId, "quantity": qty},
      ],
      "paymentMethod": "WALLET",
      "amountPaid": amountPaid,
    };

    return post("$serviceUrl/client/polls/$pollId/votes", payload);
  }

  Future<WayaRequestResponse> castFreeVote(
    num qty,
    String choiceId,
    String pollId,
  ) {
    final payload = {
      "choiceSelections": [
        {"choiceId": choiceId, "quantity": qty},
      ],
      "paymentMethod": "WALLET",
      //"amountPaid": amountPaid
    };

    return post("$serviceUrl/client/polls/$pollId/votes", payload);
  }

  Future<WayaRequestResponse> deletePoll(String pollId) {
    return delete("$serviceUrl/client/polls/$pollId");
  }

  Future<WayaRequestResponse> getAllPolls(
    int page, [
    int limit = 15,
    String? creatorId,
  ]) {
    return get(
      "$serviceUrl/client/polls?page=$page&limit=1000&orderBy=createdAt&orderDirection=DESC&status=active&pollStatus=ongoing",
    );
  }

  Future<WayaRequestResponse> getAllPendingPolls(
    int page,
    String creatorId, [
    int limit = 15,
  ]) {
    return get(
      "$serviceUrl/client/polls?page=$page&creatorId=$creatorId&limit=$limit&orderBy=createdAt&orderDirection=DESC&status=active&pollStatus=pending",
    );
  }

  Future<WayaRequestResponse> getMyPolls(String creatorId, int page) {
    return get(
      "$serviceUrl/client/polls?page=$page&creatorId=$creatorId&orderBy=createdAt&orderDirection=DESC&status=active",
    );
  }

  Future<WayaRequestResponse> getActivePolls(String creatorId, int page) {
    return get(
      "$serviceUrl/client/polls?page=$page&creatorId=$creatorId&orderBy=createdAt&orderDirection=DESC&status=active&pollStatus=ongoing",
    );
  }

  Future<WayaRequestResponse> getInActivePolls(String creatorId, int page) {
    return get(
      "$serviceUrl/client/polls?page=$page&creatorId=$creatorId&orderBy=createdAt&orderDirection=DESC&status=active&pollStatus=closed",
    );
  }

  Future<WayaRequestResponse> getDashboardPolls(String pollId) {
    return get("$serviceUrl/client/polls/$pollId/votes");
  }

  Future<WayaRequestResponse> getDashboard(String pollId) {
    return get(
      "$serviceUrl/client/polls?orderBy=createdAt&orderDirection=DESC&id=$pollId",
    );
  }

  Future<WayaRequestResponse> getPayoutCommission() {
    return get("$walletServiceUrl/client/commission/commission-rates");
  }

    Future<WayaRequestResponse> checkPayout(String referenceId) {
    return get("$walletServiceUrl/client/payout/requests?page=1&limit=10&referenceId=$referenceId");
  }

  Future<WayaRequestResponse> getPrivatePollsById(String id) {
    print("Hello ${"$serviceUrl/client/polls/$id"}");
    return get("$serviceUrl/client/polls/$id");
  }

  Future<WayaRequestResponse> getPublicPollsById(String id) {
    return get("$serviceUrl/client/polls/public/$id");
  }

  Future<WayaRequestResponse> confirmWalletPin(ConfirmWalletPin payload) {
    return post(
      'wayagram-wallet/api/v2/client/wallet-pin/confirm-pin',
      payload.toJson(),
    );
  }

  Future<WayaRequestResponse> getAPollsByUrl(String url) {
    return get("$serviceUrl/client/polls/get-id/$url");
  }

  Future<WayaRequestResponse> getAllFeedPolls() {
    return get(
      "$serviceUrl/client/polls?limit=100&page=1&orderBy=createdAt&orderDirection=DESC",
    );
  }

  Future<WayaRequestResponse> getPollPayoutRequest() {
    return get("$serviceUrl/client/polls/all/payouts?limit=10&page=1");
  }

  Future<WayaRequestResponse> getSinglePollById({required String id}) {
    return get("$serviceUrl/client/polls/$id");
  }

  Future<WayaRequestResponse> updatePollViewCount(String pollId) {
    return post('$serviceUrl/client/polls/view/:pollId', {});
  }
}

@riverpod
PollAndVotingRepository pollAndVotingRepository(Ref ref) {
  return PollAndVotingRepository(ref);
}
