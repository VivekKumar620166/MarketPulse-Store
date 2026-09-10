import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';

abstract class CatalogRemoteDataSource {
  Future<List<ProductModel>> fetchProducts({String query = ''});
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  final ApiClient _client;

  CatalogRemoteDataSourceImpl(this._client);

  @override
  Future<List<ProductModel>> fetchProducts({String query = ''}) async {
    final trimmed = query.trim();
    final isSearch = trimmed.isNotEmpty;
    final response = await _client.dio.get<Map<String, dynamic>>(
      isSearch ? ApiEndpoints.searchProducts : ApiEndpoints.products,
      queryParameters: isSearch ? {'q': trimmed} : {'limit': 20},
    );
    final rawList = response.data?['products'] as List<dynamic>? ?? const [];
    return rawList.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
