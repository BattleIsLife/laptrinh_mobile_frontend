import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';

class ExpenseController extends ChangeNotifier {
  final ExpenseService _expenseService;

  ExpenseController({ExpenseService? expenseService})
      : _expenseService = expenseService ?? ExpenseService();

  static const int _pageSize = 10;

  bool _isLoading = false;
  bool _isListLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  bool _hasMore = false;
  bool _disposed = false;

  String? _errorMessage;
  Map<String, String> _fieldErrors = {};

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  int _page = 0;
  int _totalItems = 0;

  // Dùng để bỏ qua phản hồi cũ khi người dùng đổi tháng/bộ lọc liên tục.
  int _pageRequestId = 0;
  int _listRequestId = 0;

  List<ExpenseModel> _expenses = [];
  List<ExpenseCategoryModel> _categories = [];
  ExpenseStatisticModel _statistic = const ExpenseStatisticModel();
  double? _previousTotal;

  String _searchQuery = '';
  final Set<String> _categoryIds = {};
  bool? _essentialFilter;
  int? _minAmount;
  int? _maxAmount;
  String _sort = 'DESC';
  Timer? _searchDebounce;

  bool get isLoading => _isLoading;
  bool get isListLoading => _isListLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => _fieldErrors;
  int get totalItems => _totalItems;
  List<ExpenseModel> get expenses => _expenses;
  List<ExpenseCategoryModel> get categories => _categories;
  ExpenseStatisticModel get statistic => _statistic;
  double? get previousTotal => _previousTotal;

  String get searchQuery => _searchQuery;
  Set<String> get selectedCategoryIds => Set.unmodifiable(_categoryIds);
  bool? get essentialFilter => _essentialFilter;
  int? get minAmount => _minAmount;
  int? get maxAmount => _maxAmount;
  String get sort => _sort;

  int get advancedFilterCount =>
      [_essentialFilter, _minAmount, _maxAmount].where((e) => e != null).length;

  bool get hasFilters =>
      _searchQuery.isNotEmpty ||
      _categoryIds.isNotEmpty ||
      advancedFilterCount > 0;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchDebounce?.cancel();
    super.dispose();
  }

  String _message(Object e) => e is ApiException
      ? e.message
      : e.toString().replaceFirst('Exception: ', '');

  Future<void> _fetchList(int page) async {
    final requestId = ++_listRequestId;

    final result = await _expenseService.getExpenses(
      page: page,
      month: _month,
      year: _year,
      query: _searchQuery.trim(),
      categoryIds: _categoryIds.toList(),
      isEssential: _essentialFilter,
      minAmount: _minAmount,
      maxAmount: _maxAmount,
      sort: _sort,
    );

    if (requestId != _listRequestId) return;

    final items = result['expenses'] as List<ExpenseModel>;
    _expenses = page == 0 ? items : [..._expenses, ...items];
    _totalItems = result['total_items'] as int;
    _page = page;
    _hasMore = items.length >= _pageSize;
  }

  /// Tải danh sách và thống kê của một tháng.
  Future<void> loadExpenseData({
    required int month,
    required int year,
    int page = 0,
  }) async {
    final requestId = ++_pageRequestId;

    _month = month;
    _year = year;
    _isLoading = true;
    _isListLoading = false;
    _isLoadingMore = false;
    _errorMessage = null;
    _expenses = [];
    _totalItems = 0;
    _hasMore = false;
    _statistic = const ExpenseStatisticModel();
    _previousTotal = null;
    notifyListeners();

    final previous = DateTime(year, month - 1);
    final previousRequest = _expenseService
        .getStatistic(month: previous.month, year: previous.year)
        .then<double?>((s) => double.tryParse(s.totalExpense))
        .catchError((_) => null);

    try {
      final results = await Future.wait<Object?>([
        _fetchList(page),
        _expenseService.getStatistic(month: month, year: year),
        previousRequest,
      ]);

      if (requestId != _pageRequestId) return;
      _statistic = results[1] as ExpenseStatisticModel;
      _previousTotal = results[2] as double?;
    } catch (e) {
      if (requestId == _pageRequestId) _errorMessage = _message(e);
    } finally {
      if (requestId == _pageRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Chỉ tải lại danh sách khi đổi tìm kiếm/lọc/sắp xếp.
  Future<void> _refreshList() async {
    _isListLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _expenses = [];
    _hasMore = false;
    notifyListeners();

    final request = _fetchList(0);
    final requestId = _listRequestId;

    try {
      await request;
    } catch (e) {
      if (requestId == _listRequestId) _errorMessage = _message(e);
    } finally {
      if (requestId == _listRequestId) {
        _isListLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isListLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    final request = _fetchList(_page + 1);
    final requestId = _listRequestId;

    try {
      await request;
    } catch (e) {
      if (requestId == _listRequestId) _errorMessage = _message(e);
    } finally {
      if (requestId == _listRequestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _refreshList);
  }

  /// id == null nghĩa là chọn "Tất cả".
  Future<void> toggleCategory(String? id) {
    if (id == null) {
      _categoryIds.clear();
    } else if (!_categoryIds.remove(id)) {
      _categoryIds.add(id);
    }
    return _refreshList();
  }

  Future<void> setAdvancedFilters({
    bool? isEssential,
    int? minAmount,
    int? maxAmount,
  }) {
    _essentialFilter = isEssential;
    _minAmount = minAmount;
    _maxAmount = maxAmount;
    return _refreshList();
  }

  Future<void> setSort(String sort) {
    _sort = sort;
    return _refreshList();
  }

  Future<void> loadCategories() async {
    try {
      _categories = await _expenseService.getCategories();
    } catch (e) {
      _errorMessage = _message(e);
    } finally {
      notifyListeners();
    }
  }

  Future<ExpenseModel?> getExpenseById(int id) async {
    try {
      return await _expenseService.getExpenseById(id);
    } catch (e) {
      _errorMessage = _message(e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteExpense(
    int id, {
    required int month,
    required int year,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _expenseService.deleteExpense(id);
      await loadExpenseData(month: month, year: year);
      return true;
    } catch (e) {
      _errorMessage = _message(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearFormErrors() {
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();
  }

  String _normalizeAmount(String rawAmount) {
    final integerPart = rawAmount.trim().split('.').first;
    final parsed = int.tryParse(integerPart.replaceAll(RegExp(r'[^0-9]'), ''));
    return parsed == null || parsed < 1 ? '' : parsed.toString();
  }

  bool _validate(String amount, String name, String description) {
    _fieldErrors = {
      if (amount.isEmpty || amount.length > 13)
        'amount': 'Số tiền tối thiểu 1 đ và tối đa 13 chữ số',
      if (name.isEmpty) 'name': 'Tên chi tiêu không được để trống',
      if (name.length > 50) 'name': 'Tên chi tiêu không được quá 50 ký tự',
      if (description.length > 255)
        'description': 'Mô tả không được quá 255 ký tự',
    };
    return _fieldErrors.isEmpty;
  }

  void _handleSubmitError(Object e) {
    _errorMessage = _message(e);

    if (e is! ApiException) return;
    final data = e.responseData;
    if (data is Map && data['errors'] is Map) {
      _fieldErrors = (data['errors'] as Map).map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      );
      final category = _fieldErrors['category'];
      if (category != null) _fieldErrors['category_id'] = category;
      // Hiện lỗi cụ thể trên thông báo, kể cả khi form chưa có ô tương ứng.
      _errorMessage = (data['errors'] as Map).values.join('\n');
    }
  }

  Future<ExpenseModel?> createExpense({
    required String amount,
    required String categoryId,
    required String categoryName,
    required String transactionDate,
    String? name,
    String? title,
    bool? isEssential,
    String? description,
    int? refreshMonth,
    int? refreshYear,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final cleanAmount = _normalizeAmount(amount);
      final cleanDesc = (description ?? '').trim();

      // Khi form cũ chưa có ô "Tên giao dịch" thì lấy tạm từ mô tả/danh mục.
      var cleanName = (name ?? title ?? '').trim();
      if (cleanName.isEmpty) {
        final fallback = cleanDesc.isNotEmpty ? cleanDesc : categoryName;
        cleanName = fallback.length > 50
            ? fallback.substring(0, 50)
            : fallback;
      }

      if (!_validate(cleanAmount, cleanName, cleanDesc)) return null;

      await _expenseService.createExpense(
        name: cleanName,
        amount: cleanAmount,
        categoryId: categoryId,
        isEssential: isEssential ?? false,
        transactionDate: transactionDate,
        description: cleanDesc,
      );

      final date = DateTime.tryParse(transactionDate);
      final month = refreshMonth ?? date?.month;
      final year = refreshYear ?? date?.year;
      if (month != null && year != null) {
        await loadExpenseData(month: month, year: year);
      }

      return ExpenseModel(
        id: 0,
        name: cleanName,
        amount: cleanAmount,
        categoryId: categoryId,
        categoryName: categoryName,
        transactionDate: transactionDate,
        description: cleanDesc,
        isEssential: isEssential ?? false,
      );
    } catch (e) {
      _handleSubmitError(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ExpenseModel?> updateExpense({
    required int id,
    required String amount,
    required String categoryId,
    required String categoryName,
    required String transactionDate,
    String? name,
    bool? isEssential,
    String? description,
    int? refreshMonth,
    int? refreshYear,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final cleanAmount = _normalizeAmount(amount);
      final cleanDesc = (description ?? '').trim();

      // Giữ nguyên tên và is_essential cũ nếu form không gửi lên.
      final current = name == null || isEssential == null
          ? await _expenseService.getExpenseById(id)
          : null;
      var cleanName = (name ?? current?.name ?? '').trim();
      if (name == null && cleanName.isEmpty) cleanName = categoryName;

      if (!_validate(cleanAmount, cleanName, cleanDesc)) return null;

      await _expenseService.updateExpense(
        id,
        name: cleanName,
        amount: cleanAmount,
        categoryId: categoryId,
        isEssential: isEssential ?? current?.isEssential ?? false,
        transactionDate: transactionDate,
        description: cleanDesc,
      );

      final updated = await _expenseService.getExpenseById(id);

      if (refreshMonth != null && refreshYear != null) {
        await loadExpenseData(month: refreshMonth, year: refreshYear);
      }

      return updated;
    } catch (e) {
      _handleSubmitError(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
