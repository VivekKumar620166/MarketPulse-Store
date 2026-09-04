import '../entities/cart_line_entity.dart';
import '../repositories/cart_repository.dart';

class SubmitBulkOrderUseCase {
  final CartRepository _repository;

  const SubmitBulkOrderUseCase(this._repository);

  Future<bool> call({
    required List<CartLineEntity> lines,
    required String poReference,
  }) async {
    if (lines.isEmpty) return false;
    final submitted = await _repository.submitBulkOrder(
      lines: lines,
      poReference: poReference,
    );
    if (submitted) {
      await _repository.saveCart(const []);
    }
    return submitted;
  }
}
