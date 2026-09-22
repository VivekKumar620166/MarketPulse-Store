import '../entities/rfq_message_entity.dart';

abstract class RfqRepository {
  Future<List<RfqMessageEntity>> loadThread();
  Future<List<RfqMessageEntity>> sendInquiry(String messageText, {double? targetRateUsd});
  Future<List<RfqMessageEntity>> acceptQuote(String messageId);
  Future<List<RfqMessageEntity>> counterOffer(String messageId);
}
