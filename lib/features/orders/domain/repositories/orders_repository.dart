import '../entities/purchase_order_entity.dart';

abstract class OrdersRepository {
  Future<List<PurchaseOrderEntity>> loadOrders();
  Future<List<PurchaseOrderEntity>> saveOrder(PurchaseOrderEntity order);
  Future<List<PurchaseOrderEntity>> advanceOrderStage(String poReference);
}
