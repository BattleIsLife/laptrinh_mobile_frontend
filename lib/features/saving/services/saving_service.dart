import '../../../core/network/api_client.dart';
import '../models/saving_goal_model.dart';

/// Kết quả phân trang cho danh sách mục tiêu tiết kiệm.
class SavingPageResult {
  final List<SavingGoalModel> items;
  final int currentPage;
  final int? totalPages;
  final int? totalItems;
  final bool hasMore;

  const SavingPageResult({
    required this.items,
    required this.currentPage,
    this.totalPages,
    this.totalItems,
    required this.hasMore,
  });
}

/// Service gọi trực tiếp các API Quản lý mục tiêu tiết kiệm (/api/savings).
class SavingService {
  final ApiClient _apiClient;

  SavingService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  static const String _savingsPath = '/api/savings';

  /// GET `/api/savings` hoặc `/api/savings?page=<page>&month=<m>&year=<y>`
  Future<SavingPageResult> getSavingsPaged({
    int page = 1,
    int pageSize = 10,
    int? month,
    int? year,
    String? token,
  }) async {
    final queryParams = <String, dynamic>{'page': page};
    if (month != null && year != null) {
      queryParams['month'] = month;
      queryParams['year'] = year;
    }

    final response = await _apiClient.get(
      _savingsPath,
      queryParams: queryParams,
      token: token,
    );

    final rawData = response['data'];
    final items = rawData is List
        ? rawData
            .map((e) => SavingGoalModel.fromJson(e as Map<String, dynamic>))
            .toList()
        : <SavingGoalModel>[];

    final pagination = response['pagination'] is Map<String, dynamic>
        ? response['pagination'] as Map<String, dynamic>
        : response;

    final parsedPage = _toNullableInt(
          pagination['current_page'] ?? pagination['page'],
        ) ??
        page;
    final totalPages = _toNullableInt(
      pagination['total_pages'] ?? pagination['totalPages'],
    );
    final totalItems = _toNullableInt(
      pagination['total_items'] ?? pagination['total'],
    );
    final rawHasMore = pagination['has_more'] ?? pagination['hasMore'];

    final bool hasMore;
    if (rawHasMore is bool) {
      hasMore = rawHasMore;
    } else if (totalPages != null) {
      hasMore = parsedPage < totalPages;
    } else {
      hasMore = items.length >= pageSize;
    }

    return SavingPageResult(
      items: items,
      currentPage: parsedPage,
      totalPages: totalPages,
      totalItems: totalItems,
      hasMore: hasMore,
    );
  }

  static int? _toNullableInt(dynamic value) {
    if (value is int) return value;
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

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
    String? targetDate,
    double? interestRate,
    String? token,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'target_amount': targetAmount,
      'monthly_contribution': monthlyContribution,
    };
    if (targetDate != null && targetDate.trim().isNotEmpty) {
      body['target_date'] = targetDate.trim();
    }
    if (interestRate != null) {
      body['interest_rate'] = interestRate;
    }

    final response = await _apiClient.post(
      _savingsPath,
      body: body,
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
    if (targetDate != null) {
      body['target_date'] =
          targetDate.trim().isEmpty ? null : targetDate.trim();
    }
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
