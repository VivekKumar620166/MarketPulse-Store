import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/retailer_session_entity.dart';

class RetailerSessionModel {
  final String retailerId;
  final String storeName;
  final String gstin;
  final String email;
  final double creditLimitUsd;
  final double creditUsedUsd;
  final DeliverySlotWindow preferredSlot;

  const RetailerSessionModel({
    required this.retailerId,
    required this.storeName,
    required this.gstin,
    required this.email,
    required this.creditLimitUsd,
    required this.creditUsedUsd,
    required this.preferredSlot,
  });

  factory RetailerSessionModel.fromJson(Map<String, dynamic> json) => RetailerSessionModel(
        retailerId: json['retailerId'] as String,
        storeName: json['storeName'] as String,
        gstin: json['gstin'] as String,
        email: json['email'] as String,
        creditLimitUsd: (json['creditLimitUsd'] as num).toDouble(),
        creditUsedUsd: (json['creditUsedUsd'] as num).toDouble(),
        preferredSlot: DeliverySlotWindow.values.byName(json['preferredSlot'] as String),
      );

  factory RetailerSessionModel.fromEntity(RetailerSessionEntity e) => RetailerSessionModel(
        retailerId: e.retailerId,
        storeName: e.storeName,
        gstin: e.gstin,
        email: e.email,
        creditLimitUsd: e.creditLimitUsd,
        creditUsedUsd: e.creditUsedUsd,
        preferredSlot: e.preferredSlot,
      );

  RetailerSessionEntity toEntity() => RetailerSessionEntity(
        retailerId: retailerId,
        storeName: storeName,
        gstin: gstin,
        email: email,
        creditLimitUsd: creditLimitUsd,
        creditUsedUsd: creditUsedUsd,
        preferredSlot: preferredSlot,
      );

  Map<String, dynamic> toJson() => {
        'retailerId': retailerId,
        'storeName': storeName,
        'gstin': gstin,
        'email': email,
        'creditLimitUsd': creditLimitUsd,
        'creditUsedUsd': creditUsedUsd,
        'preferredSlot': preferredSlot.name,
      };
}
