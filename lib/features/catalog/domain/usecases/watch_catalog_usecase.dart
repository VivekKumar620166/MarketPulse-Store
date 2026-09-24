import '../../../../core/enums/store_enums.dart';
import '../entities/product_entity.dart';
import '../repositories/catalog_repository.dart';

class WatchCatalogUseCase {
  final CatalogRepository _repository;

  const WatchCatalogUseCase(this._repository);

  Stream<CatalogBatchEntity> call({
    String query = '',
    String category = 'All',
    ProductSortOrder sortOrder = ProductSortOrder.relevance,
  }) async* {
    await for (final batch in _repository.watchProducts(query: query)) {
      var filtered = batch.items;
      if (category != 'All') {
        filtered = filtered.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
      } else {
        filtered = List<ProductEntity>.from(filtered);
      }

      switch (sortOrder) {
        case ProductSortOrder.relevance:
          break;
        case ProductSortOrder.priceAsc:
          filtered.sort((a, b) => a.priceUsd.compareTo(b.priceUsd));
        case ProductSortOrder.priceDesc:
          filtered.sort((a, b) => b.priceUsd.compareTo(a.priceUsd));
        case ProductSortOrder.highestStock:
          filtered.sort((a, b) => b.stock.compareTo(a.stock));
      }

      yield CatalogBatchEntity(
        items: filtered,
        isFromStaleCache: batch.isFromStaleCache,
      );
    }
  }
}
