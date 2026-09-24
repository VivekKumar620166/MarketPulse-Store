import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/rfq_message_entity.dart';

class RfqMessageModel {
  final String id;
  final String text;
  final bool isFromBuyer;
  final double? quotedUnitRateUsd;
  final RfqThreadStatus status;
  final DateTime sentAt;

  const RfqMessageModel({
    required this.id,
    required this.text,
    required this.isFromBuyer,
    this.quotedUnitRateUsd,
    this.status = RfqThreadStatus.open,
    required this.sentAt,
  });

  factory RfqMessageModel.fromJson(Map<String, dynamic> json) => RfqMessageModel(
        id: json['id'] as String,
        text: json['text'] as String,
        isFromBuyer: json['isFromBuyer'] as bool,
        quotedUnitRateUsd: (json['quotedUnitRateUsd'] as num?)?.toDouble(),
        status: json['status'] == null
            ? RfqThreadStatus.open
            : RfqThreadStatus.values.byName(json['status'] as String),
        sentAt: DateTime.parse(json['sentAt'] as String),
      );

  factory RfqMessageModel.fromEntity(RfqMessageEntity entity) => RfqMessageModel(
        id: entity.id,
        text: entity.text,
        isFromBuyer: entity.isFromBuyer,
        quotedUnitRateUsd: entity.quotedUnitRateUsd,
        status: entity.status,
        sentAt: entity.sentAt,
      );

  RfqMessageEntity toEntity() => RfqMessageEntity(
        id: id,
        text: text,
        isFromBuyer: isFromBuyer,
        quotedUnitRateUsd: quotedUnitRateUsd,
        status: status,
        sentAt: sentAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isFromBuyer': isFromBuyer,
        'quotedUnitRateUsd': quotedUnitRateUsd,
        'status': status.name,
        'sentAt': sentAt.toIso8601String(),
      };
}
