import '../../../core/network/api_client.dart';
import '../models/asset_model.dart';

/// Service gọi trực tiếp các API Quản lý tài sản (/api/assets).
class AssetService {
  final ApiClient _apiClient;

  AssetService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static const String _assetsPath = '/api/assets';

  /// GET `/api/assets` hoặc `/api/assets?page=<page>&month=<m>&year=<y>`
  Future<List<AssetModel>> getAssets({
    int? page,
    int? month,
    int? year,
    String? token,
  }) async {
    final queryParams = <String, dynamic>{};
    if (page != null) queryParams['page'] = page;
    if (month != null && year != null) {
      queryParams['month'] = month;
      queryParams['year'] = year;
    }

    final response = await _apiClient.get(
      _assetsPath,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
      token: token,
    );

    final rawData = response['data'];
    if (rawData is List) {
      return rawData
          .map((e) => AssetModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// GET `/api/assets?asset_id=<id>`
  Future<AssetModel> getAssetById(int assetId, {String? token}) async {
    final response = await _apiClient.get(
      _assetsPath,
      queryParams: {'asset_id': assetId},
      token: token,
    );

    final rawData = response['data'];
    if (rawData is List && rawData.isNotEmpty) {
      return AssetModel.fromJson(rawData.first as Map<String, dynamic>);
    } else if (rawData is Map<String, dynamic>) {
      return AssetModel.fromJson(rawData);
    }
    throw ApiException('Không tìm thấy dữ liệu!');
  }

  /// POST `/api/assets`
  Future<String> addAsset({
    required String assetType,
    required String name,
    required double currentValue,
    String? token,
  }) async {
    final response = await _apiClient.post(
      _assetsPath,
      body: {
        'asset_type': assetType,
        'name': name,
        'current_value': currentValue,
      },
      token: token,
    );
    return response['message']?.toString() ?? 'Đã thêm tài sản thành công';
  }

  /// PATCH `/api/assets`
  Future<String> updateAsset({
    required int assetId,
    required String assetType,
    required String name,
    required double currentValue,
    String? token,
  }) async {
    final response = await _apiClient.patch(
      _assetsPath,
      body: {
        'asset_id': assetId,
        'asset_type': assetType,
        'name': name,
        'current_value': currentValue,
      },
      token: token,
    );
    return response['message']?.toString() ?? 'Sửa tài sản thành công';
  }

  /// DELETE `/api/assets`
  Future<String> deleteAsset(int assetId, {String? token}) async {
    final response = await _apiClient.delete(
      _assetsPath,
      body: {'asset_id': assetId},
      token: token,
    );
    return response['message']?.toString() ?? 'Đã xóa tài sản thành công';
  }
}
