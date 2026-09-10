import '../../domain/entities/product_entity.dart';

class ProductModel {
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

  const ProductModel({
    required this.id,
    required this.skuCode,
    required this.title,
    required this.category,
    required this.mrpUsd,
    required this.priceUsd,
    required this.moq,
    required this.stock,
    required this.batchExpiry,
    this.slabs = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final price = (json['price'] as num?)?.toDouble() ?? 0.0;
    final rawSlabs = json['slabs'] as List<dynamic>?;
    final parsedSlabs = rawSlabs == null
        ? [
            WholesaleSlabEntity(minQty: 10, unitPriceUsd: double.parse((price * 0.92).toStringAsFixed(2))),
            WholesaleSlabEntity(minQty: 25, unitPriceUsd: double.parse((price * 0.85).toStringAsFixed(2))),
          ]
        : rawSlabs
            .map(
              (s) => WholesaleSlabEntity(
                minQty: (s['minQty'] as num).toInt(),
                unitPriceUsd: (s['unitPriceUsd'] as num).toDouble(),
              ),
            )
            .toList();

    return ProductModel(
      id: (json['id'] as num).toInt(),
      skuCode: json['sku'] as String? ?? 'SKU-${json['id']}',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      mrpUsd: (json['mrp'] as num?)?.toDouble() ?? double.parse((price * 1.28).toStringAsFixed(2)),
      priceUsd: price,
      moq: (json['moq'] as num?)?.toInt() ?? 5,
      stock: (json['stock'] as num?)?.toDouble() ?? 0.0,
      batchExpiry: json['expiry'] as String? ?? '11/2027',
      slabs: parsedSlabs,
    );
  }

  factory ProductModel.fromEntity(ProductEntity entity) => ProductModel(
        id: entity.id,
        skuCode: entity.skuCode,
        title: entity.title,
        category: entity.category,
        mrpUsd: entity.mrpUsd > 0 ? entity.mrpUsd : entity.priceUsd * 1.25,
        priceUsd: entity.priceUsd,
        moq: entity.moq,
        stock: entity.stock,
        batchExpiry: entity.batchExpiry,
        slabs: entity.slabs,
      );

  ProductEntity toEntity() => ProductEntity(
        id: id,
        skuCode: skuCode,
        title: title,
        category: category,
        mrpUsd: mrpUsd,
        priceUsd: priceUsd,
        moq: moq,
        stock: stock,
        batchExpiry: batchExpiry,
        slabs: slabs,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': skuCode,
        'title': title,
        'category': category,
        'mrp': mrpUsd,
        'price': priceUsd,
        'moq': moq,
        'stock': stock,
        'expiry': batchExpiry,
        'slabs': slabs.map((s) => {'minQty': s.minQty, 'unitPriceUsd': s.unitPriceUsd}).toList(),
      };
}
