import '../entities/purchase_order_entity.dart';
import '../repositories/orders_repository.dart';

class PlaceOrderRecordUseCase {
  final OrdersRepository _repository;

  const PlaceOrderRecordUseCase(this._repository);

  Future<List<PurchaseOrderEntity>> call(PurchaseOrderEntity order) =>
      _repository.saveOrder(order);
}
