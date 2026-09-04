import '../entities/cart_line_entity.dart';

abstract class CartRepository {
  Future<List<CartLineEntity>> loadCart();
  Future<void> saveCart(List<CartLineEntity> lines);
  Future<bool> submitBulkOrder({required List<CartLineEntity> lines, required String poReference});
}
