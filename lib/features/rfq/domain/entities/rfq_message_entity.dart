import 'package:equatable/equatable.dart';
import '../../../../core/enums/store_enums.dart';

class RfqMessageEntity extends Equatable {
  final String id;
  final String text;
  final bool isFromBuyer;
  final double? quotedUnitRateUsd;
  final RfqThreadStatus status;
  final DateTime sentAt;

  const RfqMessageEntity({
    required this.id,
    required this.text,
    required this.isFromBuyer,
    this.quotedUnitRateUsd,
    this.status = RfqThreadStatus.open,
    required this.sentAt,
  });

  RfqMessageEntity copyWith({
    double? quotedUnitRateUsd,
    RfqThreadStatus? status,
  }) {
    return RfqMessageEntity(
      id: id,
      text: text,
      isFromBuyer: isFromBuyer,
      quotedUnitRateUsd: quotedUnitRateUsd ?? this.quotedUnitRateUsd,
      status: status ?? this.status,
      sentAt: sentAt,
    );
  }

  @override
  List<Object?> get props => [id, text, isFromBuyer, quotedUnitRateUsd, status, sentAt];
}
