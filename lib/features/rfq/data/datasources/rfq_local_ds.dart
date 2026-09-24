import 'dart:convert';
import '../../../../core/constants/key_constants.dart';
import '../../../../core/services/swr_cache_service.dart';
import '../models/rfq_message_model.dart';

abstract class RfqLocalDataSource {
  Future<List<RfqMessageModel>> readThread();
  Future<void> saveThread(List<RfqMessageModel> messages);
}

class RfqLocalDataSourceImpl implements RfqLocalDataSource {
  final KeyValueCache _cache;

  RfqLocalDataSourceImpl(this._cache);

  @override
  Future<List<RfqMessageModel>> readThread() async {
    final raw = await _cache.read(KeyConstants.rfqStorageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => RfqMessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveThread(List<RfqMessageModel> messages) async {
    await _cache.write(KeyConstants.rfqStorageKey, jsonEncode(messages.map((e) => e.toJson()).toList()));
  }
}
