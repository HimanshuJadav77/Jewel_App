import 'package:bhagwatiadmin/core/base/base_repository.dart';
import 'package:bhagwatiadmin/core/network/api_response.dart';
import 'package:image_picker/image_picker.dart';

abstract class LotRepository extends BaseRepository {
  Future<ApiResponse<List<Map<String, dynamic>>>> getKarigars();
  Future<ApiResponse<List<Map<String, dynamic>>>> getKarigarSuppliers();
  Future<ApiResponse<List<Map<String, dynamic>>>> getStockCounters();
  Future<ApiResponse<List<Map<String, dynamic>>>> getProductTypes();
  Future<ApiResponse<List<Map<String, dynamic>>>> getAllProducts();
  Future<ApiResponse<List<Map<String, dynamic>>>> getQCList();
  Future<ApiResponse<Map<String, dynamic>>> saveLotForm(Map<String, dynamic> lotData);
  Future<ApiResponse<Map<String, dynamic>>> saveTag(Map<String, dynamic> tagData, XFile? imageFile);
  Future<ApiResponse<void>> sendTagToPrint(Map<String, dynamic> tagData);
}
