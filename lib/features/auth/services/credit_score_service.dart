import '../../../core/network/api_client.dart';
import '../models/credit_score_model.dart';

class CreditScoreService {
  final ApiClient _apiClient;

  CreditScoreService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  /// POST api/credit_score/calculate
  Future<CreditScoreModel> calculateCreditScore() async {
    try {
      final res = _asMap(
        await _apiClient.post('/api/credit_score/calculate', body: const {}),
      );

      final status = res['status']?.toString().toLowerCase();
      if (status == 'false' || status == 'error') {
        final message =
            (res['message'] ?? 'Không thể tính điểm tín dụng').toString();

        if (res['required_data'] is Map) {
          final reqMap = Map<String, dynamic>.from(res['required_data'] as Map);
          throw IncompleteCreditDataException(
            message: message,
            requiredData: reqMap.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            ),
          );
        }
        throw Exception(message);
      }

      final dataMap = _asMap(res['data']);
      return CreditScoreModel.fromJson(dataMap.isNotEmpty ? dataMap : res);
    } catch (e) {
      if (e is IncompleteCreditDataException) rethrow;
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('409') || msg.contains('Dữ liệu chưa đầy đủ')) {
        throw const IncompleteCreditDataException(
          message: 'Dữ liệu chưa đầy đủ, hãy bổ sung theo yêu cầu',
          requiredData: {},
        );
      }
      throw Exception(msg);
    }
  }

  /// GET api/credit_score
  Future<CreditScoreModel?> getLatestCreditScore() async {
    try {
      final res = _asMap(await _apiClient.get('/api/credit_score'));
      final status = res['status']?.toString().toLowerCase();
      final message = (res['message'] ?? '').toString();

      if (status == 'false' || status == 'error') {
        if (message.contains('Không tìm thấy dữ liệu điểm tín dụng')) {
          return null;
        }
        throw Exception(
          message.isNotEmpty ? message : 'Không thể lấy điểm tín dụng',
        );
      }

      final dataMap = _asMap(res['data']);
      if (dataMap.isEmpty) return null;
      return CreditScoreModel.fromJson(dataMap);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Không tìm thấy dữ liệu điểm tín dụng')) {
        return null;
      }
      throw Exception(msg);
    }
  }

  /// GET api/credit_score/history
  Future<List<CreditScoreModel>> getCreditScoreHistory() async {
    final res = _asMap(await _apiClient.get('/api/credit_score/history'));
    final status = res['status']?.toString().toLowerCase();
    if (status == 'false' || status == 'error') {
      throw Exception(
        (res['message'] ?? 'Không thể lấy lịch sử điểm tín dụng').toString(),
      );
    }

    final rawList = res['data'] is List ? res['data'] as List : const [];
    return rawList
        .map((item) => CreditScoreModel.fromJson(_asMap(item)))
        .toList();
  }

  /// GET api/credit_score/recommendation/:id
  Future<List<CreditRecommendationModel>> getRecommendations(int scoreId) async {
    final res = _asMap(
      await _apiClient.get('/api/credit_score/recommendation/$scoreId'),
    );
    
    final status = res['status']?.toString().toLowerCase();
    if (status == 'false' || status == 'error') {
      throw Exception(
        (res['message'] ?? 'Không thể lấy khuyến nghị điểm tín dụng').toString(),
      );
    }

    final rawList = res['data'] is List ? res['data'] as List : const [];
    return rawList
        .map((item) => CreditRecommendationModel.fromJson(_asMap(item)))
        .toList();
  }
}