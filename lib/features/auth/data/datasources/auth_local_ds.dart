import 'dart:convert';
import '../../../../core/constants/key_constants.dart';
import '../../../../core/services/swr_cache_service.dart';
import '../models/retailer_session_model.dart';

abstract class AuthLocalDataSource {
  Future<RetailerSessionModel?> readSession();
  Future<void> saveSession(RetailerSessionModel model);
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final KeyValueCache _cache;

  AuthLocalDataSourceImpl(this._cache);

  @override
  Future<RetailerSessionModel?> readSession() async {
    final raw = await _cache.read(KeyConstants.sessionStorageKey);
    if (raw == null) return null;
    return RetailerSessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSession(RetailerSessionModel model) async {
    await _cache.write(KeyConstants.sessionStorageKey, jsonEncode(model.toJson()));
  }

  @override
  Future<void> clearSession() async {
    await _cache.remove(KeyConstants.sessionStorageKey);
  }
}
