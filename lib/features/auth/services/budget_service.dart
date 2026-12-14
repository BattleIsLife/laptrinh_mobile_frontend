import '../../../core/network/api_client.dart';
import '../models/budget_model.dart';

class BudgetService {
  final ApiClient _apiClient;

  BudgetService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  // GET /api/budget?month=...&year=...
  Future<Map<String, dynamic>> getBudgets({
    required int month,
    required int year,
  }) async {
    final response = await _apiClient.get(
      '/api/budget',
      queryParams: {
        'month': month,
        'year': year,
      },
    );

    final period = response['period'] is Map
        ? Map<String, dynamic>.from(response['period'] as Map)
        : <String, dynamic>{};

    final summary = response['summary'] is Map
        ? Map<String, dynamic>.from(response['summary'] as Map)
        : <String, dynamic>{};

    final data = response['data'] is List
        ? response['data'] as List
        : <dynamic>[];

    final budgets = data
        .whereType<Map>()
        .map(
          (item) => BudgetModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    return {
      'budgets': budgets,
      'summary': BudgetSummary.fromJson(
        summary,
        daysRemaining:
            int.tryParse('${period['days_remaining'] ?? 0}') ?? 0,
      ),
      'total_items':
          int.tryParse('${response['total_items'] ?? data.length}') ??
              data.length,
    };
  }

  // GET /api/budget/:id
  Future<BudgetModel> getBudgetById(int id) async {
    final response = await _apiClient.get('/api/budget/$id');

    final dynamic rawData = response['data'] ?? response;

    if (rawData is! Map) {
      throw Exception('Dữ liệu chi tiết ngân sách không hợp lệ');
    }

    return BudgetModel.fromJson(
      Map<String, dynamic>.from(rawData),
    );
  }

  // POST /api/budget
  Future<void> createBudget({
    required String categoryId,
    required String amount,
    required int month,
    required int year,
  }) async {
    await _apiClient.post(
      '/api/budget',
      body: {
        'category': int.tryParse(categoryId) ?? categoryId,
        'amount': amount,
        'month': month,
        'year': year,
      },
    );
  }

  // PUT /api/budget/:id
  Future<void> updateBudget(
    int id, {
    required String categoryId,
    required String amount,
    required int month,
    required int year,
  }) async {
    await _apiClient.put(
      '/api/budget/$id',
      body: {
        'category': int.tryParse(categoryId) ?? categoryId,
        'amount': amount,
        'month': month,
        'year': year,
      },
    );
  }

  // DELETE /api/budget/:id
  Future<void> deleteBudget(int id) async {
    await _apiClient.delete('/api/budget/$id');
  }
}