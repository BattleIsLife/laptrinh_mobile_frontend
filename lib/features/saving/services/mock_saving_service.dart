import '../../../core/network/api_client.dart';
import '../models/saving_goal_model.dart';
import 'saving_service.dart';

/// Mock Service dùng để test giao diện Mục tiêu tiết kiệm offline
/// mà không cần bật Backend Node.js / Docker.
class MockSavingService extends SavingService {
  final Duration delay;

  MockSavingService({this.delay = const Duration(milliseconds: 300)});

  final List<SavingGoalModel> _savings = [
    const SavingGoalModel(
      id: 1,
      userId: 1,
      name: 'Quỹ khẩn cấp 6 tháng',
      targetAmount: 60000000,
      currentAmount: 36000000,
      monthlyContribution: 5000000,
      interestRate: 5.5,
      targetDate: '2027-06-30',
      status: 'ACTIVE',
      createdAt: '2026-10-01T08:00:00.000Z',
      updatedAt: '2026-11-15T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 2,
      userId: 1,
      name: 'Mua laptop làm việc',
      targetAmount: 30000000,
      currentAmount: 30000000,
      monthlyContribution: 5000000,
      interestRate: 0.0,
      targetDate: '2026-12-31',
      status: 'COMPLETED',
      createdAt: '2026-06-01T08:00:00.000Z',
      updatedAt: '2026-11-20T08:00:00.000Z',
    ),
  ];

  int _nextId = 3;

  @override
  Future<List<SavingGoalModel>> getSavings({
    int? page,
    int? month,
    int? year,
    String? token,
  }) async {
    await Future.delayed(delay);
    if (month != null && year != null) {
      final prefix = '$year-${month.toString().padLeft(2, '0')}';
      return _savings.where((s) => s.createdAt.startsWith(prefix)).toList();
    }
    return List.from(_savings);
  }

  @override
  Future<SavingGoalModel> getSavingById(int savingId, {String? token}) async {
    await Future.delayed(delay);
    final index = _savings.indexWhere((e) => e.id == savingId);
    if (index == -1) {
      throw ApiException('Không tìm thấy mục tiêu tiết kiệm', statusCode: 404);
    }
    return _savings[index];
  }

  @override
  Future<String> addSaving({
    required String name,
    required double targetAmount,
    required double monthlyContribution,
    required String targetDate,
    required double interestRate,
    String? token,
  }) async {
    await Future.delayed(delay);
    final now = DateTime.now().toIso8601String();
    _savings.add(
      SavingGoalModel(
        id: _nextId++,
        userId: 1,
        name: name,
        targetAmount: targetAmount,
        currentAmount: 0,
        monthlyContribution: monthlyContribution,
        interestRate: interestRate,
        targetDate: targetDate,
        status: 'ACTIVE',
        createdAt: now,
        updatedAt: now,
      ),
    );
    return 'Đã thêm mục tiêu tiết kiệm thành công';
  }

  @override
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
    await Future.delayed(delay);
    final index = _savings.indexWhere((e) => e.id == savingId);
    if (index == -1) {
      throw ApiException('Không tìm thấy mục tiêu tiết kiệm', statusCode: 404);
    }
    final old = _savings[index];
    final nextTarget = targetAmount ?? old.targetAmount;
    final nextCurrent = currentAmount ?? old.currentAmount;
    final nextStatus =
        status ?? (nextCurrent >= nextTarget ? 'COMPLETED' : old.status);

    _savings[index] = SavingGoalModel(
      id: old.id,
      userId: old.userId,
      name: name ?? old.name,
      targetAmount: nextTarget,
      currentAmount: nextCurrent,
      monthlyContribution: monthlyContribution ?? old.monthlyContribution,
      interestRate: interestRate ?? old.interestRate,
      targetDate: targetDate ?? old.targetDate,
      status: nextStatus,
      createdAt: old.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );
    return 'Đã sửa mục tiêu tiết kiệm thành công';
  }

  @override
  Future<String> deleteSaving(int savingId, {String? token}) async {
    await Future.delayed(delay);
    final index = _savings.indexWhere((e) => e.id == savingId);
    if (index == -1) {
      throw ApiException('Không tìm thấy mục tiêu tiết kiệm', statusCode: 404);
    }
    _savings.removeAt(index);
    return 'Đã xóa mục tiêu tiết kiệm thành công';
  }
}
