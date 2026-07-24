import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:image_picker/image_picker.dart';

/// Repository interface contract for all Master Data operations.
abstract class MasterDataRepository extends BaseRepository {
  Future<ApiResponse<List<dynamic>>> getCategories();
  Future<ApiResponse<dynamic>> addOrEditCategory(String? id, String title, String description, XFile? imageFile);

  Future<ApiResponse<List<dynamic>>> getStockCounters();
  Future<ApiResponse<dynamic>> addOrEditStockCounter(String? id, String title);

  Future<ApiResponse<List<dynamic>>> getCities();
  Future<ApiResponse<List<dynamic>>> getKarats();
  Future<ApiResponse<List<dynamic>>> getPolishColors();
  Future<ApiResponse<List<dynamic>>> getProductNames();
  Future<ApiResponse<List<dynamic>>> getProductTypes();
  Future<ApiResponse<List<dynamic>>> getSizes();
  Future<ApiResponse<List<dynamic>>> getStoneColors();
  Future<ApiResponse<List<dynamic>>> getSubProducts();
}
