import '../../domain/entities/purchase_order_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_local_ds.dart';
import '../models/purchase_order_model.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersLocalDataSource _local;

  OrdersRepositoryImpl(this._local);

  @override
  Future<List<PurchaseOrderEntity>> loadOrders() async {
    final stored = await _local.readOrders();
    return stored.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<PurchaseOrderEntity>> saveOrder(PurchaseOrderEntity order) async {
    final current = await loadOrders();
    final updated = [order, ...current];
    await _local.writeOrders(updated.map(PurchaseOrderModel.fromEntity).toList());
    return updated;
  }

  @override
  Future<List<PurchaseOrderEntity>> advanceOrderStage(String poReference) async {
    final current = await loadOrders();
    final updated = [
      for (final order in current)
        if (order.poReference == poReference) order.advanceStage() else order,
    ];
    await _local.writeOrders(updated.map(PurchaseOrderModel.fromEntity).toList());
    return updated;
  }
}
