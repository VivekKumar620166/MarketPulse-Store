import '../entities/rfq_message_entity.dart';
import '../repositories/rfq_repository.dart';

class SendRfqUseCase {
  final RfqRepository _repository;

  const SendRfqUseCase(this._repository);

  Future<List<RfqMessageEntity>> call(String text, {double? targetRateUsd}) =>
      _repository.sendInquiry(text, targetRateUsd: targetRateUsd);
}
