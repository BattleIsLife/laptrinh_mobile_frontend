import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/health_score_model.dart';
import '../services/health_score_service.dart';

/// Controller quản lý trạng thái, lịch sử đánh giá và khuyến nghị Điểm sức khỏe tài chính.
class HealthScoreController extends ChangeNotifier {
  final HealthScoreService _service;
  final String? token;

  List<HealthScoreHistoryItem> history = [];
  int? selectedHistoryId;

  HealthScoreModel? data;
  List<HealthRecommendation> recommendations = [];
  bool isLoading = false;
  bool isReEvaluating = false;
  bool showRecommendations = true;
  String? errorMessage;

  HealthScoreController({
    HealthScoreService? service,
    this.token,
  }) : _service = service ?? HealthScoreService();

  HealthScoreHistoryItem? get selectedHistoryItem {
    if (selectedHistoryId == null) return null;
    for (final item in history) {
      if (item.id == selectedHistoryId) return item;
    }
    return null;
  }

  /// Tải danh sách lịch sử đánh giá và tự động mở bản ghi mới nhất.
  Future<void> fetchHealthScore() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final list = await _service.getHealthScoreHistory(token: token);
      history = list;

      if (list.isEmpty) {
        selectedHistoryId = null;
        data = null;
        recommendations = [];
      } else {
        final targetId = (selectedHistoryId != null &&
                list.any((item) => item.id == selectedHistoryId))
            ? selectedHistoryId!
            : list.first.id;
        selectedHistoryId = targetId;
        final detail = await _service.getHealthScoreDetail(
          healthScoreId: targetId,
          token: token,
        );
        data = detail;
        recommendations = detail.generateRecommendations();
      }
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải lịch sử điểm sức khỏe tài chính.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Chọn 1 bản ghi từ lịch sử đánh giá để xem chi tiết.
  Future<void> selectHistoryItem(int healthScoreId) async {
    if (isLoading || isReEvaluating) return;

    selectedHistoryId = healthScoreId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final detail = await _service.getHealthScoreDetail(
        healthScoreId: healthScoreId,
        token: token,
      );
      data = detail;
      recommendations = detail.generateRecommendations();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải chi tiết bản ghi đánh giá.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Chấm điểm mới cho tháng/năm hiện tại và cập nhật lại danh sách lịch sử.
  Future<bool> reEvaluate() async {
    if (isLoading || isReEvaluating) return false;

    isReEvaluating = true;
    errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final result = await _service.getHealthScore(
        month: now.month,
        year: now.year,
        token: token,
      );
      data = result;
      recommendations = result.generateRecommendations();
      showRecommendations = true;

      // Làm mới danh sách lịch sử sau khi chấm điểm mới
      try {
        final list = await _service.getHealthScoreHistory(token: token);
        history = list;
        if (list.isNotEmpty) {
          selectedHistoryId = list.first.id;
        }
      } catch (_) {
        // Giữ kết quả vừa tính toán nếu tải danh sách lịch sử gặp lỗi tạm thời
      }

      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      return false;
    } catch (e) {
      errorMessage = 'Không thể đánh giá lại điểm sức khỏe tài chính.';
      return false;
    } finally {
      isReEvaluating = false;
      notifyListeners();
    }
  }

  /// Sinh lại danh sách khuyến nghị theo quy tắc API từ kết quả hiện tại.
  void regenerateRecommendations() {
    if (data == null) return;
    recommendations = data!.generateRecommendations();
    showRecommendations = true;
    notifyListeners();
  }
}
