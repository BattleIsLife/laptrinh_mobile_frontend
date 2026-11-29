import '../../../core/network/api_client.dart';
import '../models/health_score_model.dart';

/// Service gọi API Tính toán điểm sức khỏe tài chính (/api/health_score).
class HealthScoreService {
  final ApiClient _apiClient;

  HealthScoreService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static const String _healthScorePath = '/api/health_score';

  /// GET `/api/health_score?month=<month>&year=<year>`
  Future<HealthScoreModel> getHealthScore({
    required int month,
    required int year,
    String? token,
  }) async {
    final response = await _apiClient.get(
      _healthScorePath,
      queryParams: {
        'month': month,
        'year': year,
      },
      token: token,
    );

    return HealthScoreModel.fromJson(response);
  }
}
