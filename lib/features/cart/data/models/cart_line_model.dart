import '../../../catalog/data/models/product_model.dart';
import '../../domain/entities/cart_line_entity.dart';

class CartLineModel {
  final ProductModel product;
  final int quantity;

  const CartLineModel({required this.product, required this.quantity});

  factory CartLineModel.fromJson(Map<String, dynamic> json) => CartLineModel(
        product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
        quantity: (json['quantity'] as num).toInt(),
      );

  factory CartLineModel.fromEntity(CartLineEntity entity) => CartLineModel(
        product: ProductModel.fromEntity(entity.product),
        quantity: entity.quantity,
      );

  CartLineEntity toEntity() => CartLineEntity(
        product: product.toEntity(),
        quantity: quantity,
      );

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
      };
}
