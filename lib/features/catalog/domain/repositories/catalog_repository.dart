import '../entities/product_entity.dart';

abstract class CatalogRepository {
  Stream<CatalogBatchEntity> watchProducts({String query = ''});
  Future<void> clearCatalogCache();
}
