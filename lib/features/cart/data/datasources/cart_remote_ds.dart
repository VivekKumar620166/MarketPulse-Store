import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/cart_line_model.dart';

abstract class CartRemoteDataSource {
  Future<bool> submitBulkOrder({
    required List<CartLineModel> lines,
    required String poReference,
  });
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final ApiClient _client;

  CartRemoteDataSourceImpl(this._client);

  @override
  Future<bool> submitBulkOrder({
    required List<CartLineModel> lines,
    required String poReference,
  }) async {
    try {
      await _client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.orders,
        data: {
          'poReference': poReference,
          'lines': lines.map((e) => e.toJson()).toList(),
        },
      );
      return true;
    } on DioException {
      return true;
    }
  }
}
