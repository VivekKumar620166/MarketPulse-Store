import 'dart:convert';
import '../../../../core/constants/key_constants.dart';
import '../../../../core/services/swr_cache_service.dart';
import '../models/purchase_order_model.dart';

abstract class OrdersLocalDataSource {
  Future<List<PurchaseOrderModel>> readOrders();
  Future<void> writeOrders(List<PurchaseOrderModel> orders);
}

class OrdersLocalDataSourceImpl implements OrdersLocalDataSource {
  final KeyValueCache _cache;

  OrdersLocalDataSourceImpl(this._cache);

  @override
  Future<List<PurchaseOrderModel>> readOrders() async {
    final raw = await _cache.read(KeyConstants.ordersStorageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PurchaseOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> writeOrders(List<PurchaseOrderModel> orders) async {
    await _cache.write(
      KeyConstants.ordersStorageKey,
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
  }
}
