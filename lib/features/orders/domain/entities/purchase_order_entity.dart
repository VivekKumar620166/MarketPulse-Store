import 'package:equatable/equatable.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../cart/domain/entities/cart_line_entity.dart';

class PurchaseOrderEntity extends Equatable {
  final String poReference;
  final List<CartLineEntity> lines;
  final double payableTotalUsd;
  final PoOrderStatus status;
  final DateTime createdAt;

  const PurchaseOrderEntity({
    required this.poReference,
    required this.lines,
    required this.payableTotalUsd,
    required this.status,
    required this.createdAt,
  });

  PurchaseOrderEntity advanceStage() {
    final next = switch (status) {
      PoOrderStatus.pending => PoOrderStatus.approved,
      PoOrderStatus.approved => PoOrderStatus.dispatched,
      PoOrderStatus.dispatched => PoOrderStatus.delivered,
      PoOrderStatus.delivered => PoOrderStatus.delivered,
    };
    return PurchaseOrderEntity(
      poReference: poReference,
      lines: lines,
      payableTotalUsd: payableTotalUsd,
      status: next,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [poReference, lines, payableTotalUsd, status, createdAt];
}
