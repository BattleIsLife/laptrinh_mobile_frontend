import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';

class BudgetController extends ChangeNotifier {
  final BudgetService _service;

  BudgetController({BudgetService? service})
      : _service = service ?? BudgetService();

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isLoadingDetail = false;
  bool _disposed = false;

  String? _errorMessage;

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  List<BudgetModel> _budgets = [];
  BudgetSummary _summary = const BudgetSummary();

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get isLoadingDetail => _isLoadingDetail;

  String? get errorMessage => _errorMessage;

  int get month => _month;
  int get year => _year;

  List<BudgetModel> get budgets => _budgets;
  BudgetSummary get summary => _summary;

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  String _message(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  // Lấy danh sách ngân sách theo tháng/năm.
  Future<void> loadBudgets({
    int? month,
    int? year,
  }) async {
    _month = month ?? _month;
    _year = year ?? _year;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getBudgets(
        month: _month,
        year: _year,
      );

      _budgets = result['budgets'] as List<BudgetModel>;
      _summary = result['summary'] as BudgetSummary;
    } catch (error) {
      _errorMessage = _message(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Lấy chi tiết ngân sách theo ID.
  // Sử dụng GET /api/budget/:id.
  Future<BudgetModel?> loadBudgetDetail(int id) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final budget = await _service.getBudgetById(id);
      return budget;
    } catch (error) {
      _errorMessage = _message(error);
      return null;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  // Tạo ngân sách.
  Future<bool> createBudget({
    required String categoryId,
    required String amount,
    required int month,
    required int year,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.createBudget(
        categoryId: categoryId,
        amount: amount,
        month: month,
        year: year,
      );

      await loadBudgets(
        month: month,
        year: year,
      );

      return true;
    } catch (error) {
      _errorMessage = _message(error);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Cập nhật ngân sách.
  Future<bool> updateBudget(
    int id, {
    required String categoryId,
    required String amount,
    required int month,
    required int year,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.updateBudget(
        id,
        categoryId: categoryId,
        amount: amount,
        month: month,
        year: year,
      );

      await loadBudgets(
        month: month,
        year: year,
      );

      return true;
    } catch (error) {
      _errorMessage = _message(error);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Xóa ngân sách.
  Future<bool> deleteBudget(int id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteBudget(id);

      await loadBudgets();

      return true;
    } catch (error) {
      _errorMessage = _message(error);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}