import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/saving_goal_model.dart';
import '../services/saving_service.dart';

/// Controller quản lý trạng thái và nghiệp vụ Mục tiêu tiết kiệm.
class SavingController extends ChangeNotifier {
  final SavingService _service;
  final String? token;

  static const int pageSize = 10;

  List<SavingGoalModel> savings = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  int? totalPages;
  int? totalItems;

  String? errorMessage;
  String? successMessage;

  int? filterMonth;
  int? filterYear;

  SavingController({SavingService? service, this.token})
      : _service = service ?? SavingService();

  double get totalTarget {
    double sum = 0;
    for (final item in savings) {
      sum += item.targetAmount;
    }
    return sum;
  }

  double get totalSaved {
    double sum = 0;
    for (final item in savings) {
      sum += item.currentAmount;
    }
    return sum;
  }

  /// Kiểm tra số thập phân dương, tối đa 2 chữ số sau dấu phẩy.
  static bool isValidPositiveDecimal2(String text) {
    final trimmed = text.trim();
    final regex = RegExp(r'^\d+(\.\d{1,2})?$');
    if (!regex.hasMatch(trimmed)) return false;
    final val = double.tryParse(trimmed) ?? 0;
    return val > 0;
  }

  Future<void> fetchSavings({int page = 1}) async {
    isLoading = true;
    isLoadingMore = false;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getSavingsPaged(
        page: page,
        pageSize: pageSize,
        month: filterMonth,
        year: filterYear,
        token: token,
      );
      savings = result.items;
      currentPage = result.currentPage;
      totalPages = result.totalPages;
      totalItems = result.totalItems;
      hasMore = result.hasMore;
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải danh sách mục tiêu tiết kiệm.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Tải thêm mục tiêu tiết kiệm ở trang tiếp theo.
  Future<void> loadMoreSavings() async {
    if (isLoading || isLoadingMore || !hasMore) return;

    isLoadingMore = true;
    errorMessage = null;
    notifyListeners();

    final nextPage = currentPage + 1;
    try {
      final result = await _service.getSavingsPaged(
        page: nextPage,
        pageSize: pageSize,
        month: filterMonth,
        year: filterYear,
        token: token,
      );
      final existingIds = savings.map((e) => e.id).toSet();
      final newItems =
          result.items.where((e) => !existingIds.contains(e.id)).toList();
      savings = [...savings, ...newItems];
      currentPage = result.currentPage;
      totalPages = result.totalPages;
      totalItems = result.totalItems;
      hasMore = newItems.isEmpty ? false : result.hasMore;
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Không thể tải thêm mục tiêu tiết kiệm.';
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  void setDateFilter(int? month, int? year) {
    filterMonth = month;
    filterYear = year;
    fetchSavings();
  }

  void clearDateFilter() {
    filterMonth = null;
    filterYear = null;
    fetchSavings();
  }

  String? _validateSavingInputs({
    required String name,
    required String targetAmountText,
    required String monthlyContributionText,
    required String interestRateText,
    required String targetDateText,
  }) {
    if (name.trim().isEmpty) {
      return 'Vui lòng nhập tên mục tiêu tiết kiệm';
    }
    if (!isValidPositiveDecimal2(targetAmountText)) {
      return 'Mục tiêu đạt được phải là 1 số thập phân dương, tối đa 2 chữ số sau dấu phảy';
    }
    if (!isValidPositiveDecimal2(monthlyContributionText)) {
      return 'Đóng góp hàng tháng phải là 1 số thập phân dương, tối đa 2 chữ số sau dấu phảy';
    }
    final targetVal = double.parse(targetAmountText.trim());
    final monthlyVal = double.parse(monthlyContributionText.trim());
    if (monthlyVal > targetVal) {
      return 'Đóng góp hàng tháng không được lớn hơn mục tiêu đề ra';
    }
    if (!isValidPositiveDecimal2(interestRateText)) {
      return 'Lãi suất là 1 số thập phân dương, tối đa 2 chữ số sau dấu phảy';
    }
    final parsedDate = DateTime.tryParse(targetDateText.trim());
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (parsedDate == null || !parsedDate.isAfter(today)) {
      return 'Thời gian hoàn thành mục tiêu không hợp lệ, phải lớn hơn ngày hiện tại';
    }
    return null;
  }

  Future<bool> addSaving({
    required String name,
    required String targetAmountText,
    required String monthlyContributionText,
    required String interestRateText,
    required String targetDateText,
  }) async {
    final err = _validateSavingInputs(
      name: name,
      targetAmountText: targetAmountText,
      monthlyContributionText: monthlyContributionText,
      interestRateText: interestRateText,
      targetDateText: targetDateText,
    );
    if (err != null) {
      errorMessage = err;
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.addSaving(
        name: name.trim(),
        targetAmount: double.parse(targetAmountText.trim()),
        monthlyContribution: double.parse(monthlyContributionText.trim()),
        targetDate: targetDateText.trim(),
        interestRate: double.parse(interestRateText.trim()),
        token: token,
      );
      await fetchSavings();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi thêm mục tiêu tiết kiệm.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSaving({
    required int savingId,
    required String name,
    required String targetAmountText,
    required String monthlyContributionText,
    required String interestRateText,
    required String targetDateText,
    required String status,
    required double currentAmount,
  }) async {
    final err = _validateSavingInputs(
      name: name,
      targetAmountText: targetAmountText,
      monthlyContributionText: monthlyContributionText,
      interestRateText: interestRateText,
      targetDateText: targetDateText,
    );
    if (err != null) {
      errorMessage = err;
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.updateSaving(
        savingId: savingId,
        name: name.trim(),
        targetAmount: double.parse(targetAmountText.trim()),
        monthlyContribution: double.parse(monthlyContributionText.trim()),
        targetDate: targetDateText.trim(),
        interestRate: double.parse(interestRateText.trim()),
        status: status,
        currentAmount: currentAmount,
        token: token,
      );
      await fetchSavings();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi sửa mục tiêu tiết kiệm.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Đóng tiền thêm vào mục tiêu tiết kiệm (gọi PATCH /api/savings).
  Future<bool> depositMoney({
    required SavingGoalModel goal,
    required String depositText,
  }) async {
    if (!isValidPositiveDecimal2(depositText)) {
      errorMessage = 'Số tiền nạp phải là số dương hợp lệ';
      notifyListeners();
      return false;
    }

    final depositVal = double.parse(depositText.trim());
    final newCurrentAmount = goal.currentAmount + depositVal;
    final newStatus =
        newCurrentAmount >= goal.targetAmount ? 'COMPLETED' : goal.status;

    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.updateSaving(
        savingId: goal.id,
        currentAmount: newCurrentAmount,
        status: newStatus,
        token: token,
      );
      await fetchSavings();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi đóng tiền vào mục tiêu.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSaving(int savingId) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      successMessage = await _service.deleteSaving(savingId, token: token);
      await fetchSavings();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Lỗi khi xóa mục tiêu tiết kiệm.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
