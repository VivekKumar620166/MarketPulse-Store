import '../../domain/entities/cart_line_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_ds.dart';
import '../datasources/cart_remote_ds.dart';
import '../models/cart_line_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _local;
  final CartRemoteDataSource _remote;

  CartRepositoryImpl({
    required CartLocalDataSource local,
    required CartRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<List<CartLineEntity>> loadCart() async {
    final models = await _local.readLines();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveCart(List<CartLineEntity> lines) async {
    await _local.writeLines(lines.map(CartLineModel.fromEntity).toList());
  }

  @override
  Future<bool> submitBulkOrder({
    required List<CartLineEntity> lines,
    required String poReference,
  }) async {
    return _remote.submitBulkOrder(
      lines: lines.map(CartLineModel.fromEntity).toList(),
      poReference: poReference,
    );
  }
}
