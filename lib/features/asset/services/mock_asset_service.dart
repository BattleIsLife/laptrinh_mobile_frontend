import '../../../core/network/api_client.dart';
import '../models/asset_model.dart';
import 'asset_service.dart';

/// Mock Service dùng để test giao diện Quản lý Tài sản offline
/// mà không cần bật Backend Node.js / Docker.
class MockAssetService extends AssetService {
  final Duration delay;

  MockAssetService({this.delay = const Duration(milliseconds: 300)});

  final List<AssetModel> _assets = [
    const AssetModel(
      id: 1,
      userId: 1,
      assetType: 'REAL_ESTATE',
      name: 'Căn hộ chung cư Hà Nội',
      currentValue: 2500000000,
      createdAt: '2026-10-01T08:00:00.000Z',
      updatedAt: '2026-11-01T08:00:00.000Z',
    ),
    const AssetModel(
      id: 2,
      userId: 1,
      assetType: 'GOLD',
      name: 'Vàng SJC 2 lượng',
      currentValue: 165000000,
      createdAt: '2026-10-15T08:00:00.000Z',
      updatedAt: '2026-11-05T08:00:00.000Z',
    ),
    const AssetModel(
      id: 3,
      userId: 1,
      assetType: 'CASH',
      name: 'Tiền mặt & Quỹ dự phòng',
      currentValue: 45000000,
      createdAt: '2026-11-01T08:00:00.000Z',
      updatedAt: '2026-11-10T08:00:00.000Z',
    ),
  ];

  int _nextId = 4;

  @override
  Future<List<AssetModel>> getAssets({
    int? page,
    int? month,
    int? year,
    String? token,
  }) async {
    await Future.delayed(delay);
    if (month != null && year != null) {
      final prefix = '$year-${month.toString().padLeft(2, '0')}';
      return _assets.where((a) => a.createdAt.startsWith(prefix)).toList();
    }
    return List.from(_assets);
  }

  @override
  Future<AssetModel> getAssetById(int assetId, {String? token}) async {
    await Future.delayed(delay);
    final index = _assets.indexWhere((e) => e.id == assetId);
    if (index == -1) {
      throw ApiException('Không tìm thấy tài sản', statusCode: 404);
    }
    return _assets[index];
  }

  @override
  Future<String> addAsset({
    required String assetType,
    required String name,
    required double currentValue,
    String? token,
  }) async {
    await Future.delayed(delay);
    final now = DateTime.now().toIso8601String();
    _assets.add(
      AssetModel(
        id: _nextId++,
        userId: 1,
        assetType: assetType,
        name: name,
        currentValue: currentValue,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return 'Đã thêm tài sản thành công';
  }

  @override
  Future<String> updateAsset({
    required int assetId,
    required String assetType,
    required String name,
    required double currentValue,
    String? token,
  }) async {
    await Future.delayed(delay);
    final index = _assets.indexWhere((e) => e.id == assetId);
    if (index == -1) {
      throw ApiException('Không tìm thấy tài sản', statusCode: 404);
    }
    final old = _assets[index];
    _assets[index] = AssetModel(
      id: old.id,
      userId: old.userId,
      assetType: assetType,
      name: name,
      currentValue: currentValue,
      createdAt: old.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );
    return 'Sửa tài sản thành công';
  }

  @override
  Future<String> deleteAsset(int assetId, {String? token}) async {
    await Future.delayed(delay);
    final index = _assets.indexWhere((e) => e.id == assetId);
    if (index == -1) {
      throw ApiException('Không tìm thấy tài sản', statusCode: 404);
    }
    _assets.removeAt(index);
    return 'Đã xóa tài sản thành công';
  }
}
