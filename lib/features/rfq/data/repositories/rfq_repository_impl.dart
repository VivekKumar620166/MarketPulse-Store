import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/rfq_message_entity.dart';
import '../../domain/repositories/rfq_repository.dart';
import '../datasources/rfq_local_ds.dart';
import '../datasources/rfq_remote_ds.dart';
import '../models/rfq_message_model.dart';

class RfqRepositoryImpl implements RfqRepository {
  final RfqLocalDataSource _local;
  final RfqRemoteDataSource _remote;

  RfqRepositoryImpl({
    required RfqLocalDataSource local,
    required RfqRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<List<RfqMessageEntity>> loadThread() async {
    final stored = await _local.readThread();
    return stored.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<RfqMessageEntity>> sendInquiry(String messageText, {double? targetRateUsd}) async {
    final trimmed = messageText.trim();
    final current = await _local.readThread();
    if (trimmed.isEmpty) return current.map((e) => e.toEntity()).toList();

    final now = DateTime.now();
    final buyerMsg = RfqMessageModel(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      isFromBuyer: true,
      quotedUnitRateUsd: targetRateUsd,
      status: RfqThreadStatus.open,
      sentAt: now,
    );
    final deskAck = await _remote.dispatchInquiry(trimmed, targetRateUsd: targetRateUsd);
    final updated = [...current, buyerMsg, deskAck];
    await _local.saveThread(updated);
    return updated.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<RfqMessageEntity>> acceptQuote(String messageId) async {
    final current = await loadThread();
    final updated = [
      for (final msg in current)
        if (msg.id == messageId) msg.copyWith(status: RfqThreadStatus.accepted) else msg,
    ];
    await _local.saveThread(updated.map(RfqMessageModel.fromEntity).toList());
    return updated;
  }

  @override
  Future<List<RfqMessageEntity>> counterOffer(String messageId) async {
    final current = await loadThread();
    final updated = [
      for (final msg in current)
        if (msg.id == messageId)
          msg.copyWith(
            status: RfqThreadStatus.countered,
            quotedUnitRateUsd:
                msg.quotedUnitRateUsd == null ? null : double.parse((msg.quotedUnitRateUsd! * 0.95).toStringAsFixed(2)),
          )
        else
          msg,
    ];
    await _local.saveThread(updated.map(RfqMessageModel.fromEntity).toList());
    return updated;
  }
}
