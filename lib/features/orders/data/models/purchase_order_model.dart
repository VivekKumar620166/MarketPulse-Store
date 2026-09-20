import '../../../../core/enums/store_enums.dart';
import '../../../cart/data/models/cart_line_model.dart';
import '../../domain/entities/purchase_order_entity.dart';

class PurchaseOrderModel {
  final String poReference;
  final List<CartLineModel> lines;
  final double payableTotalUsd;
  final PoOrderStatus status;
  final DateTime createdAt;

  const PurchaseOrderModel({
    required this.poReference,
    required this.lines,
    required this.payableTotalUsd,
    required this.status,
    required this.createdAt,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) => PurchaseOrderModel(
        poReference: json['poReference'] as String,
        lines: (json['lines'] as List<dynamic>)
            .map((e) => CartLineModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        payableTotalUsd: (json['payableTotalUsd'] as num).toDouble(),
        status: PoOrderStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  factory PurchaseOrderModel.fromEntity(PurchaseOrderEntity e) => PurchaseOrderModel(
        poReference: e.poReference,
        lines: e.lines.map(CartLineModel.fromEntity).toList(),
        payableTotalUsd: e.payableTotalUsd,
        status: e.status,
        createdAt: e.createdAt,
      );

  PurchaseOrderEntity toEntity() => PurchaseOrderEntity(
        poReference: poReference,
        lines: lines.map((l) => l.toEntity()).toList(),
        payableTotalUsd: payableTotalUsd,
        status: status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'poReference': poReference,
        'lines': lines.map((e) => e.toJson()).toList(),
        'payableTotalUsd': payableTotalUsd,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };
}
