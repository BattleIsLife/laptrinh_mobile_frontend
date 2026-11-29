import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/asset_model.dart';
import '../services/asset_service.dart';

/// Controller quản lý trạng thái và nghiệp vụ Tài sản.
class AssetController extends ChangeNotifier {
  final AssetService _service;
  final String? token;

  List<AssetModel> assets = [];
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  int? filterMonth;
  int? filterYear;

  AssetController({AssetService? service, this.token})
      : _service = service ?? AssetService();

  double get totalValue {
    double sum = 0;
    for (final item in assets) {
      sum += item.currentValue;
    }
    return sum;
  }

  /// Kiểm tra số thập phân dương, tối đa 2 chữ số sau dấu phẩy.
  static bool isValidPositiveDecimal2(String text) {
    final trimmed = text.trim();
    final regex = RegExp(r'^\d+(\.\d{1,2})?$');
    if (!regex.hasMatch(trimmed)) return false;
    final val = double.tryParse(trimmed) ?? 0;
    return val > 0;
  }

  Future<void> fetchAssets({int? page}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      assets = await _service.getAssets(
        page: page,
        month: filterMonth,
        year: filterYear,
        token: token,
      );
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải danh sách tài sản.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setDateFilter(int? month, int? year) {
    filterMonth = month;
    filterYear = year;
    fetchAssets();
  }

  void clearDateFilter() {
    filterMonth = null;
    filterYear = null;
    fetchAssets();
  }

  Future<bool> addAsset({
    required String assetType,
    required String name,
    required String currentValueText,
  }) async {
    if (name.trim().isEmpty) {
      errorMessage = 'Vui lòng nhập tên tài sản';
      notifyListeners();
      return false;
    }
    if (!isValidPositiveDecimal2(currentValueText)) {
      errorMessage =
          'Giá trị hiện tại phải là 1 số thập phân dương, tối đa 2 chữ số sau dấu phảy';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.addAsset(
        assetType: assetType,
        name: name.trim(),
        currentValue: double.parse(currentValueText.trim()),
        token: token,
      );
      await fetchAssets();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi thêm tài sản.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAsset({
    required int assetId,
    required String assetType,
    required String name,
    required String currentValueText,
  }) async {
    if (name.trim().isEmpty) {
      errorMessage = 'Vui lòng nhập tên tài sản';
      notifyListeners();
      return false;
    }
    if (!isValidPositiveDecimal2(currentValueText)) {
      errorMessage =
          'Giá trị hiện tại phải là 1 số thập phân dương, tối đa 2 chữ số sau dấu phảy';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.updateAsset(
        assetId: assetId,
        assetType: assetType,
        name: name.trim(),
        currentValue: double.parse(currentValueText.trim()),
        token: token,
      );
      await fetchAssets();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi sửa tài sản.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAsset(int assetId) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.deleteAsset(assetId, token: token);
      await fetchAssets();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi xóa tài sản.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
