import 'dart:convert';
import '../../../../core/services/swr_cache_service.dart';
import '../../domain/entities/product_entity.dart';
import '../models/product_model.dart';

abstract class CatalogLocalDataSource {
  Future<SwrEntry<List<ProductModel>>?> readCachedProducts(String cacheKey);
  Future<void> cacheProducts(String cacheKey, List<ProductModel> items);
  Future<void> clearCatalogCache();
  List<ProductModel> fallbackProducts(String query);
}

class CatalogLocalDataSourceImpl implements CatalogLocalDataSource {
  final KeyValueCache _cache;

  static const List<ProductModel> _offlineDefaults = [
    ProductModel(
      id: 1,
      skuCode: 'DX-GLU-101',
      title: 'Smart Glucose Meter Kit',
      category: 'Diagnostics',
      mrpUsd: 34.0,
      priceUsd: 24.5,
      moq: 5,
      stock: 180,
      batchExpiry: '09/2028',
      slabs: [WholesaleSlabEntity(minQty: 10, unitPriceUsd: 22.0), WholesaleSlabEntity(minQty: 25, unitPriceUsd: 19.8)],
    ),
    ProductModel(
      id: 2,
      skuCode: 'DX-OXI-104',
      title: 'Digital Pulse Oximeter Pro',
      category: 'Diagnostics',
      mrpUsd: 22.0,
      priceUsd: 16.0,
      moq: 5,
      stock: 145,
      batchExpiry: '04/2028',
      slabs: [WholesaleSlabEntity(minQty: 10, unitPriceUsd: 14.5), WholesaleSlabEntity(minQty: 25, unitPriceUsd: 13.0)],
    ),
    ProductModel(
      id: 3,
      skuCode: 'FM-ORS-202',
      title: 'Rapid Electrolyte Pack (50x)',
      category: 'FMCG',
      mrpUsd: 15.0,
      priceUsd: 11.2,
      moq: 10,
      stock: 640,
      batchExpiry: '07/2027',
      slabs: [WholesaleSlabEntity(minQty: 20, unitPriceUsd: 10.1), WholesaleSlabEntity(minQty: 50, unitPriceUsd: 9.2)],
    ),
    ProductModel(
      id: 4,
      skuCode: 'CC-BOX-310',
      title: 'Thermal Courier Cooler 12L',
      category: 'Logistics',
      mrpUsd: 62.0,
      priceUsd: 48.0,
      moq: 2,
      stock: 44,
      batchExpiry: '12/2030',
      slabs: [WholesaleSlabEntity(minQty: 6, unitPriceUsd: 44.0), WholesaleSlabEntity(minQty: 12, unitPriceUsd: 40.5)],
    ),
    ProductModel(
      id: 5,
      skuCode: 'OT-NEB-405',
      title: 'Compressor Nebulizer Compact',
      category: 'Devices',
      mrpUsd: 42.0,
      priceUsd: 31.0,
      moq: 3,
      stock: 95,
      batchExpiry: '10/2028',
      slabs: [WholesaleSlabEntity(minQty: 6, unitPriceUsd: 28.5), WholesaleSlabEntity(minQty: 15, unitPriceUsd: 26.0)],
    ),
    ProductModel(
      id: 6,
      skuCode: 'SG-GLV-512',
      title: 'Nitrile Exam Gloves Box (100s)',
      category: 'Surgical',
      mrpUsd: 12.5,
      priceUsd: 8.8,
      moq: 10,
      stock: 920,
      batchExpiry: '06/2028',
      slabs: [WholesaleSlabEntity(minQty: 20, unitPriceUsd: 7.9), WholesaleSlabEntity(minQty: 50, unitPriceUsd: 7.2)],
    ),
    ProductModel(
      id: 7,
      skuCode: 'DX-BPM-119',
      title: 'Automated Upper Arm BP Monitor',
      category: 'Diagnostics',
      mrpUsd: 54.0,
      priceUsd: 39.5,
      moq: 3,
      stock: 72,
      batchExpiry: '01/2029',
      slabs: [WholesaleSlabEntity(minQty: 6, unitPriceUsd: 36.5), WholesaleSlabEntity(minQty: 15, unitPriceUsd: 34.0)],
    ),
    ProductModel(
      id: 8,
      skuCode: 'FM-VIT-248',
      title: 'Multivitamin + Zinc Blister (30x)',
      category: 'FMCG',
      mrpUsd: 19.0,
      priceUsd: 13.4,
      moq: 8,
      stock: 510,
      batchExpiry: '05/2027',
      slabs: [WholesaleSlabEntity(minQty: 16, unitPriceUsd: 12.2), WholesaleSlabEntity(minQty: 40, unitPriceUsd: 11.0)],
    ),
  ];

  CatalogLocalDataSourceImpl(this._cache);

  @override
  Future<SwrEntry<List<ProductModel>>?> readCachedProducts(String cacheKey) async {
    final raw = await _cache.read(cacheKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final ts = DateTime.parse(decoded['ts'] as String);
    final items = (decoded['items'] as List<dynamic>)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return SwrEntry(value: items, cachedAt: ts);
  }

  @override
  Future<void> cacheProducts(String cacheKey, List<ProductModel> items) async {
    await _cache.write(
      cacheKey,
      jsonEncode({
        'ts': DateTime.now().toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
      }),
    );
  }

  @override
  Future<void> clearCatalogCache() => _cache.clear();

  @override
  List<ProductModel> fallbackProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _offlineDefaults;
    return _offlineDefaults
        .where((p) => p.title.toLowerCase().contains(q) || p.skuCode.toLowerCase().contains(q))
        .toList();
  }
}
