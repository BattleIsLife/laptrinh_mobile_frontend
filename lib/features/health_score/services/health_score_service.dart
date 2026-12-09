import '../../../core/network/api_client.dart';
import '../models/health_score_model.dart';

/// Service gọi API Tính toán & Lịch sử điểm sức khỏe tài chính (`/api/users/health_score`).
class HealthScoreService {
  final ApiClient _apiClient;

  HealthScoreService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static const String _healthScorePath = '/api/users/health_score';

  /// POST `/api/users/health_score?month=<month>&year=<year>`
  Future<HealthScoreModel> getHealthScore({
    required int month,
    required int year,
    String? token,
  }) async {
    final response = await _apiClient.post(
      '$_healthScorePath?month=$month&year=$year',
      token: token,
    );

    return HealthScoreModel.fromJson(response);
  }

  /// GET `/api/users/health_score` — Lấy danh sách lịch sử đánh giá (mới nhất -> cũ nhất).
  Future<List<HealthScoreHistoryItem>> getHealthScoreHistory({
    String? token,
  }) async {
    final response = await _apiClient.get(
      _healthScorePath,
      token: token,
    );

    final rawList = response['data'];
    if (rawList is! List) return [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(HealthScoreHistoryItem.fromJson)
        .toList();
  }

  /// GET `/api/users/health_score?health_score_id=<id>` — Lấy chi tiết 1 bản ghi lịch sử.
  Future<HealthScoreModel> getHealthScoreDetail({
    required int healthScoreId,
    String? token,
  }) async {
    final response = await _apiClient.get(
      '$_healthScorePath?health_score_id=$healthScoreId',
      token: token,
    );

    return HealthScoreModel.fromJson(response);
  }
}
