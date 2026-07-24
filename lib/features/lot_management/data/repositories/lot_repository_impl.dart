import 'package:image_picker/image_picker.dart';
import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:bhagwatiadmin/core/network/api_client.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:bhagwatiadmin/core/utils/logger.dart';
import 'package:bhagwatiadmin/features/lot_management/domain/repositories/lot_repository.dart';

class LotRepositoryImpl implements LotRepository {
  final ApiClient _apiClient;

  LotRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getKarigars() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-karigar-list',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getKarigarSuppliers() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-karigar-supplier-list',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getStockCounters() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-stock-counters',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getProductTypes() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-product-types',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getAllProducts() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-all-products',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<List<Map<String, dynamic>>>> getQCList() async {
    return await _apiClient.get<List<Map<String, dynamic>>>(
      '/get-qc-list',
      transform: (data) => data is List ? List<Map<String, dynamic>>.from(data) : [],
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> saveLotForm(Map<String, dynamic> lotData) async {
    return await _apiClient.post<Map<String, dynamic>>(
      '/add-edit-lot-form',
      body: lotData,
      transform: (data) => data is Map<String, dynamic> ? data : {},
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> saveTag(Map<String, dynamic> tagData, XFile? imageFile) async {
    return await _apiClient.post<Map<String, dynamic>>(
      '/add-edit-tag',
      body: tagData,
      transform: (data) => data is Map<String, dynamic> ? data : {},
    );
  }

  @override
  Future<ApiResponse<void>> sendTagToPrint(Map<String, dynamic> tagData) async {
    try {
      final printUrl = AppConfig.printServerUrl;
      return await _apiClient.post<void>(
        printUrl,
        body: tagData,
        requireAuth: false,
      );
    } catch (e, stack) {
      AppLogger.e('Failed to send tag to print server', e, stack, 'LotRepository');
      rethrow;
    }
  }
}
