import 'package:dio/dio.dart';
import '../../../../core/config/env_config.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_local_ds.dart';
import '../datasources/catalog_remote_ds.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogLocalDataSource _local;
  final CatalogRemoteDataSource _remote;

  CatalogRepositoryImpl({
    required CatalogLocalDataSource local,
    required CatalogRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<void> clearCatalogCache() => _local.clearCatalogCache();

  @override
  Stream<CatalogBatchEntity> watchProducts({String query = ''}) async* {
    final cacheKey = 'catalog_${query.trim().toLowerCase()}';
    final cachedEntry = await _local.readCachedProducts(cacheKey);
    if (cachedEntry != null) {
      final expired = cachedEntry.isExpired(EnvConfig.swrTtl);
      yield CatalogBatchEntity(
        items: cachedEntry.value.map((e) => e.toEntity()).toList(),
        isFromStaleCache: expired,
      );
      if (!expired) return;
    }

    try {
      final freshModels = await _remote.fetchProducts(query: query);
      await _local.cacheProducts(cacheKey, freshModels);
      yield CatalogBatchEntity(
        items: freshModels.map((e) => e.toEntity()).toList(),
        isFromStaleCache: false,
      );
    } on DioException {
      if (cachedEntry == null) {
        final fallback = _local.fallbackProducts(query).map((e) => e.toEntity()).toList();
        yield CatalogBatchEntity(items: fallback, isFromStaleCache: true);
      }
    }
  }
}
