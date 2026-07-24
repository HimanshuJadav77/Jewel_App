import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/core/utils/logger.dart';
import 'package:bhagwatiadmin/features/master_data/domain/repositories/master_data_repository.dart';

/// Concrete implementation of MasterDataRepository using ApiClient.
class MasterDataRepositoryImpl implements MasterDataRepository {
  final ApiClient _apiClient;

  MasterDataRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ApiResponse<List<dynamic>>> getCategories() async {
    try {
      return await _apiClient.get<List<dynamic>>(
        '/get-product-categories',
        transform: (data) => data is List ? data : [],
      );
    } catch (e, stack) {
      AppLogger.e('Failed to fetch categories', e, stack, 'MasterDataRepository');
      rethrow;
    }
  }

  @override
  Future<ApiResponse<dynamic>> addOrEditCategory(String? id, String title, String description, XFile? imageFile) async {
    final Map<String, dynamic> body = {
      if (id != null && id.isNotEmpty) 'id': id,
      'title': title,
      'description': description,
    };
    return await _apiClient.post<dynamic>(
      '/add-edit-product-category',
      body: body,
    );
  }

  @override
  Future<ApiResponse<List<dynamic>>> getStockCounters() async {
    return await _apiClient.get<List<dynamic>>(
      '/get-stock-counters',
      transform: (data) => data is List ? data : [],
    );
  }

  @override
  Future<ApiResponse<dynamic>> addOrEditStockCounter(String? id, String title) async {
    final Map<String, dynamic> body = {
      if (id != null && id.isNotEmpty) 'id': id,
      'title': title,
    };
    return await _apiClient.post<dynamic>(
      '/add-edit-stock-counter',
      body: body,
    );
  }

  @override
  Future<ApiResponse<List<dynamic>>> getCities() async {
    return await _apiClient.get<List<dynamic>>('/get-cities', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getKarats() async {
    return await _apiClient.get<List<dynamic>>('/get-karats', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getPolishColors() async {
    return await _apiClient.get<List<dynamic>>('/get-polish-colors', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getProductNames() async {
    return await _apiClient.get<List<dynamic>>('/get-product-names', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getProductTypes() async {
    return await _apiClient.get<List<dynamic>>('/get-product-types', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getSizes() async {
    return await _apiClient.get<List<dynamic>>('/get-sizes', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getStoneColors() async {
    return await _apiClient.get<List<dynamic>>('/get-stone-colors', transform: (data) => data is List ? data : []);
  }

  @override
  Future<ApiResponse<List<dynamic>>> getSubProducts() async {
    return await _apiClient.get<List<dynamic>>('/get-sub-products', transform: (data) => data is List ? data : []);
  }
}
