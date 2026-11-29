import '../../../core/network/api_client.dart';
import '../models/saving_goal_model.dart';

/// Service gọi trực tiếp các API Quản lý mục tiêu tiết kiệm (/api/savings).
class SavingService {
  final ApiClient _apiClient;

  SavingService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static const String _savingsPath = '/api/savings';

  /// GET `/api/savings` hoặc `/api/savings?page=<page>&month=<m>&year=<y>`
  Future<List<SavingGoalModel>> getSavings({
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
      _savingsPath,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
      token: token,
    );

    final rawData = response['data'];
    if (rawData is List) {
      return rawData
          .map((e) => SavingGoalModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// GET `/api/savings?saving_id=<id>`
  Future<SavingGoalModel> getSavingById(int savingId, {String? token}) async {
    final response = await _apiClient.get(
      _savingsPath,
      queryParams: {'saving_id': savingId},
      token: token,
    );

    final rawData = response['data'];
    if (rawData is Map<String, dynamic>) {
      return SavingGoalModel.fromJson(rawData);
    } else if (rawData is List && rawData.isNotEmpty) {
      return SavingGoalModel.fromJson(rawData.first as Map<String, dynamic>);
    }
    throw ApiException('Không tìm thấy dữ liệu!');
  }

  /// POST `/api/savings`
  Future<String> addSaving({
    required String name,
    required double targetAmount,
    required double monthlyContribution,
    required String targetDate,
    required double interestRate,
    String? token,
  }) async {
    final response = await _apiClient.post(
      _savingsPath,
      body: {
        'name': name,
        'target_amount': targetAmount,
        'monthly_contribution': monthlyContribution,
        'target_date': targetDate,
        'interest_rate': interestRate,
      },
      token: token,
    );
    return response['message']?.toString() ??
        'Đã thêm mục tiêu tiết kiệm thành công';
  }

  /// PATCH `/api/savings`
  Future<String> updateSaving({
    required int savingId,
    String? name,
    double? targetAmount,
    double? monthlyContribution,
    String? targetDate,
    double? interestRate,
    String? status,
    double? currentAmount,
    String? token,
  }) async {
    final body = <String, dynamic>{'saving_id': savingId};
    if (name != null) body['name'] = name;
    if (targetAmount != null) body['target_amount'] = targetAmount;
    if (monthlyContribution != null) {
      body['monthly_contribution'] = monthlyContribution;
    }
    if (targetDate != null) body['target_date'] = targetDate;
    if (interestRate != null) body['interest_rate'] = interestRate;
    if (status != null) body['status'] = status;
    if (currentAmount != null) body['current_amount'] = currentAmount;

    final response = await _apiClient.patch(
      _savingsPath,
      body: body,
      token: token,
    );
    return response['message']?.toString() ??
        'Đã sửa mục tiêu tiết kiệm thành công';
  }

  /// DELETE `/api/savings`
  Future<String> deleteSaving(int savingId, {String? token}) async {
    final response = await _apiClient.delete(
      _savingsPath,
      body: {'saving_id': savingId},
      token: token,
    );
    return response['message']?.toString() ??
        'Đã xóa mục tiêu tiết kiệm thành công';
  }
}
