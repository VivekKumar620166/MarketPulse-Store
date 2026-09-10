import 'package:equatable/equatable.dart';

class WholesaleSlabEntity extends Equatable {
  final int minQty;
  final double unitPriceUsd;

  const WholesaleSlabEntity({
    required this.minQty,
    required this.unitPriceUsd,
  });

  @override
  List<Object?> get props => [minQty, unitPriceUsd];
}

class ProductEntity extends Equatable {
  final int id;
  final String skuCode;
  final String title;
  final String category;
  final double mrpUsd;
  final double priceUsd;
  final int moq;
  final double stock;
  final String batchExpiry;
  final List<WholesaleSlabEntity> slabs;

  const ProductEntity({
    required this.id,
    this.skuCode = 'SKU-000',
    required this.title,
    required this.category,
    this.mrpUsd = 0.0,
    required this.priceUsd,
    this.moq = 1,
    required this.stock,
    this.batchExpiry = '12/2027',
    this.slabs = const [],
  });

  double effectiveUnitPrice(int quantity) {
    var rate = priceUsd;
    for (final slab in slabs) {
      if (quantity >= slab.minQty && slab.unitPriceUsd < rate) {
        rate = slab.unitPriceUsd;
      }
    }
    return rate;
  }

  @override
  List<Object?> get props => [
        id,
        skuCode,
        title,
        category,
        mrpUsd,
        priceUsd,
        moq,
        stock,
        batchExpiry,
        slabs,
      ];
}

class CatalogBatchEntity extends Equatable {
  final List<ProductEntity> items;
  final bool isFromStaleCache;

  const CatalogBatchEntity({
    required this.items,
    required this.isFromStaleCache,
  });

  @override
  List<Object?> get props => [items, isFromStaleCache];
}
