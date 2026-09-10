import 'package:equatable/equatable.dart';
import '../../../catalog/domain/entities/product_entity.dart';

class CartLineEntity extends Equatable {
  final ProductEntity product;
  final int quantity;

  const CartLineEntity({required this.product, required this.quantity});

  double get appliedUnitPriceUsd => product.effectiveUnitPrice(quantity);

  double get lineTotalUsd => appliedUnitPriceUsd * quantity;

  double get slabSavingsUsd => ((product.priceUsd - appliedUnitPriceUsd) * quantity).clamp(0.0, double.infinity);

  @override
  List<Object?> get props => [product, quantity];
}

class CartInvoiceSummaryEntity extends Equatable {
  final double subtotalUsd;
  final double slabSavingsUsd;
  final double gstUsd;
  final double freightUsd;
  final double payableTotalUsd;

  const CartInvoiceSummaryEntity({
    required this.subtotalUsd,
    required this.slabSavingsUsd,
    required this.gstUsd,
    required this.freightUsd,
    required this.payableTotalUsd,
  });

  @override
  List<Object?> get props => [subtotalUsd, slabSavingsUsd, gstUsd, freightUsd, payableTotalUsd];
}
