import 'package:file_saver/file_saver.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/config/environment.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/service/api_service/request_model.dart';
import 'package:wayagram/core/service/repos/base_repository_riverpod.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'transaction_repository.g.dart';

class TransactionRepository extends BaseRepositoryRiverpod {
  TransactionRepository(super.ref);

  Future<WayaRequestResponse> getUserTransactions({
    int? page = 1,
    int? limit = 100,
    String? filters,
  }) {
    print(
      "link ${'wayagram-wallet/api/v2/client/transactions?page=$page&limit=100&${filters ?? ""}'}",
    );
    return get(
      'wayagram-wallet/api/v2/client/transactions?page=$page&limit=100&${filters ?? ""}',
    );
  }

  Future<WayaRequestResponse> getSingleTransactions(String transactionId) {
    return get('wayagram-wallet/api/v2/client/transactions/$transactionId');
  }

  Future<void> getTransactionForExport(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final secureDataSource = WayaSecureDataSource();
    final startDateString = DateFormat('yyyy-MM-dd').format(startDate);
    final endDateString = DateFormat(
      'yyyy-MM-dd hh:mm a',
    ).format(endDate.add(const Duration(hours: 23, minutes: 59, seconds: 59)));
    String appliedFilter = "startDate=$startDateString&endDate=$endDateString";

    try {
      String? _ = await FileSaver.instance.saveAs(
        name: "transaction",
        link: LinkDetails(
          link:
              "${AppEnvironment.apiBaseUrl}${WayaServiceUri.wallet}/client/transactions/export?page=1&limit=1000&$appliedFilter",
          method: "GET",
          headers: {
            'Authorization': 'Bearer ${await secureDataSource.getToken()}',
          },
        ),
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
    } catch (_) {}
  }
}

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepository(ref);
}
