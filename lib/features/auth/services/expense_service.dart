import '../../../core/network/api_client.dart';
import '../models/expense_model.dart';

abstract class ExpenseService {
  factory ExpenseService({ApiClient? apiClient}) {
    return HttpExpenseService(apiClient: apiClient);
  }

  Future<List<ExpenseCategoryModel>> getCategories();

  Future<ExpenseModel> getExpenseById(int id);

  Future<Map<String, dynamic>> getExpenses({
    int page = 0,
    required int month,
    required int year,
    String? query,
    List<String> categoryIds = const [],
    bool? isEssential,
    int? minAmount,
    int? maxAmount,
    String sort = 'DESC',
  });

  Future<ExpenseStatisticModel> getStatistic({
    required int month,
    required int year,
  });

  Future<void> createExpense({
    required String name,
    required String amount,
    required String categoryId,
    required bool isEssential,
    required String transactionDate,
    String? description,
  });

  Future<void> updateExpense(
    int id, {
    required String name,
    required String amount,
    required String categoryId,
    required bool isEssential,
    required String transactionDate,
    String? description,
  });

  Future<void> deleteExpense(int id);
}

class HttpExpenseService implements ExpenseService {
  final ApiClient _apiClient;

  HttpExpenseService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<List<ExpenseCategoryModel>> getCategories() async {
    final response = await _apiClient.get(
      '/api/expense_categories/',
      requiresAuth: false,
    );

    return (response['data'] as List? ?? [])
        .map(
          (e) => ExpenseCategoryModel.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();
  }

  @override
  Future<ExpenseModel> getExpenseById(int id) async {
    final response = await _apiClient.get('/api/expense/$id');
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return ExpenseModel.fromJson(data);
  }

  @override
  Future<Map<String, dynamic>> getExpenses({
    int page = 0,
    required int month,
    required int year,
    String? query,
    List<String> categoryIds = const [],
    bool? isEssential,
    int? minAmount,
    int? maxAmount,
    String sort = 'DESC',
  }) async {
    final response = await _apiClient.get(
      '/api/expense/',
      queryParams: {
        'page': page,
        'month': month,
        'year': year,
        if (query != null && query.isNotEmpty) 'q': query,
        // Nhiều danh mục được nối bằng dấu phẩy, cần khớp với cách backend đọc.
        if (categoryIds.isNotEmpty) 'category_id': categoryIds.join(','),
        if (isEssential != null) 'is_essential': isEssential ? 1 : 0,
        if (minAmount != null) 'min_amount': minAmount,
        if (maxAmount != null) 'max_amount': maxAmount,
        'transaction_date_sort': sort,
      },
    );

    final expenses = (response['data'] as List? ?? [])
        .map((e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return {
      'expenses': expenses,
      'total_items':
          int.tryParse('${response['total_items']}') ?? expenses.length,
    };
  }

  @override
  Future<ExpenseStatisticModel> getStatistic({
    required int month,
    required int year,
  }) async {
    final response = await _apiClient.get(
      '/api/expense/statistic',
      queryParams: {'month': month, 'year': year},
    );
print('essential = ${response['essential']} | ${response.keys}');
    return ExpenseStatisticModel.fromJson(response);
  }

  Map<String, dynamic> _body({
    required String name,
    required String amount,
    required String categoryId,
    required bool isEssential,
    required String transactionDate,
    String? description,
  }) {
    return {
      'amount': amount,
      'name': name,
      'category_id': categoryId,
      'is_essential': isEssential ? '1' : '0',
      'transaction_date': transactionDate,
      // Luôn gửi để người dùng có thể xóa trắng mô tả khi sửa.
      'description': description ?? '',
    };
  }

  @override
  Future<void> createExpense({
    required String name,
    required String amount,
    required String categoryId,
    required bool isEssential,
    required String transactionDate,
    String? description,
  }) async {
    await _apiClient.post(
      '/api/expense/',
      body: _body(
        name: name,
        amount: amount,
        categoryId: categoryId,
        isEssential: isEssential,
        transactionDate: transactionDate,
        description: description,
      ),
    );
  }

  @override
  Future<void> updateExpense(
    int id, {
    required String name,
    required String amount,
    required String categoryId,
    required bool isEssential,
    required String transactionDate,
    String? description,
  }) async {
    await _apiClient.put(
      '/api/expense/$id',
      body: _body(
        name: name,
        amount: amount,
        categoryId: categoryId,
        isEssential: isEssential,
        transactionDate: transactionDate,
        description: description,
      ),
    );
  }

  @override
  Future<void> deleteExpense(int id) async {
    await _apiClient.delete('/api/expense/$id');
  }
}
