import 'dart:convert';
import '../../../../core/constants/key_constants.dart';
import '../../../../core/services/swr_cache_service.dart';
import '../models/cart_line_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartLineModel>> readLines();
  Future<void> writeLines(List<CartLineModel> lines);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final KeyValueCache _cache;

  CartLocalDataSourceImpl(this._cache);

  @override
  Future<List<CartLineModel>> readLines() async {
    final raw = await _cache.read(KeyConstants.cartStorageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => CartLineModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> writeLines(List<CartLineModel> lines) async {
    await _cache.write(KeyConstants.cartStorageKey, jsonEncode(lines.map((e) => e.toJson()).toList()));
  }
}
