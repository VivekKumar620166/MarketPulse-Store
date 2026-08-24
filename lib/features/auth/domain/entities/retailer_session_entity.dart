import 'package:equatable/equatable.dart';
import '../../../../core/enums/store_enums.dart';

class RetailerSessionEntity extends Equatable {
  final String retailerId;
  final String storeName;
  final String gstin;
  final String email;
  final double creditLimitUsd;
  final double creditUsedUsd;
  final DeliverySlotWindow preferredSlot;

  const RetailerSessionEntity({
    required this.retailerId,
    required this.storeName,
    required this.gstin,
    required this.email,
    required this.creditLimitUsd,
    required this.creditUsedUsd,
    this.preferredSlot = DeliverySlotWindow.morningSameDay,
  });

  double get availableCreditUsd => (creditLimitUsd - creditUsedUsd).clamp(0.0, creditLimitUsd);

  RetailerSessionEntity copyWith({
    double? creditUsedUsd,
    DeliverySlotWindow? preferredSlot,
  }) {
    return RetailerSessionEntity(
      retailerId: retailerId,
      storeName: storeName,
      gstin: gstin,
      email: email,
      creditLimitUsd: creditLimitUsd,
      creditUsedUsd: creditUsedUsd ?? this.creditUsedUsd,
      preferredSlot: preferredSlot ?? this.preferredSlot,
    );
  }

  @override
  List<Object?> get props => [
        retailerId,
        storeName,
        gstin,
        email,
        creditLimitUsd,
        creditUsedUsd,
        preferredSlot,
      ];
}
