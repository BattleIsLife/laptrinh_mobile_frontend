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
  bool isLoading = false;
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
      data = await _service.getHealthScore(
        month: selectedMonth,
        year: selectedYear,
        token: token,
      );
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải điểm sức khỏe tài chính.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void changeMonthYear(int month, int year) {
    selectedMonth = month;
    selectedYear = year;
    fetchHealthScore();
  }
}
