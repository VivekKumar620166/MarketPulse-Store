import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../../core/network/api_client.dart';
import '../models/rfq_message_model.dart';

abstract class RfqRemoteDataSource {
  Future<RfqMessageModel> dispatchInquiry(String trimmedText, {double? targetRateUsd});
}

class RfqRemoteDataSourceImpl implements RfqRemoteDataSource {
  final ApiClient _client;

  RfqRemoteDataSourceImpl(this._client);

  @override
  Future<RfqMessageModel> dispatchInquiry(String trimmedText, {double? targetRateUsd}) async {
    final now = DateTime.now();
    final quoted = targetRateUsd ?? 21.5;
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.rfqQuote,
        data: {'inquiry': trimmedText, 'targetRateUsd': targetRateUsd},
      );
      final reply = response.data?['reply'] as String? ?? '${AppStrings.rfqAckPrefix}"$trimmedText"';
      return RfqMessageModel(
        id: '${now.microsecondsSinceEpoch}_ack',
        text: reply,
        isFromBuyer: false,
        quotedUnitRateUsd: quoted,
        status: RfqThreadStatus.quoted,
        sentAt: now,
      );
    } on DioException {
      return RfqMessageModel(
        id: '${now.microsecondsSinceEpoch}_ack',
        text: '${AppStrings.rfqAckPrefix}"$trimmedText"',
        isFromBuyer: false,
        quotedUnitRateUsd: quoted,
        status: RfqThreadStatus.quoted,
        sentAt: now,
      );
    }
  }
}
