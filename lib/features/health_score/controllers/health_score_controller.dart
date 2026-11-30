import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/health_score_model.dart';
import '../services/health_score_service.dart';

/// Controller quản lý trạng thái và nghiệp vụ Điểm sức khỏe tài chính.
class HealthScoreController extends ChangeNotifier {
  final HealthScoreService _service;
  final String? token;

  int selectedMonth;
  int selectedYear;

  HealthScoreModel? data;
  List<HealthRecommendation> recommendations = [];
  bool isLoading = false;
  bool isReEvaluating = false;
  bool showRecommendations = true;
  String? errorMessage;

  HealthScoreController({
    HealthScoreService? service,
    this.token,
    int? initialMonth,
    int? initialYear,
  })  : _service = service ?? HealthScoreService(),
        selectedMonth = initialMonth ?? DateTime.now().month,
        selectedYear = initialYear ?? DateTime.now().year;

  Future<void> fetchHealthScore() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getHealthScore(
        month: selectedMonth,
        year: selectedYear,
        token: token,
      );
      data = result;
      recommendations = result.generateRecommendations();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải điểm sức khỏe tài chính.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Đánh giá lại điểm sức khỏe tài chính và sinh lại khuyến nghị từ dữ liệu mới nhất.
  Future<bool> reEvaluate() async {
    if (isLoading || isReEvaluating) return false;

    isReEvaluating = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getHealthScore(
        month: selectedMonth,
        year: selectedYear,
        token: token,
      );
      data = result;
      recommendations = result.generateRecommendations();
      showRecommendations = true;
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

  void changeMonthYear(int month, int year) {
    selectedMonth = month;
    selectedYear = year;
    fetchHealthScore();
  }
}
