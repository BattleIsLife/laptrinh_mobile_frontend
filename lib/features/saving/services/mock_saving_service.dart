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
      interestRate: 0.0,
      targetDate: '',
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
    const SavingGoalModel(
      id: 3,
      userId: 1,
      name: 'Du lịch Đà Nẵng',
      targetAmount: 15000000,
      currentAmount: 6500000,
      monthlyContribution: 2000000,
      interestRate: 3.5,
      targetDate: '2027-04-30',
      status: 'ACTIVE',
      createdAt: '2026-09-10T08:00:00.000Z',
      updatedAt: '2026-11-18T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 4,
      userId: 1,
      name: 'Khóa học tiếng Anh',
      targetAmount: 12000000,
      currentAmount: 8000000,
      monthlyContribution: 2000000,
      interestRate: 0.0,
      targetDate: '2027-02-28',
      status: 'ACTIVE',
      createdAt: '2026-08-15T08:00:00.000Z',
      updatedAt: '2026-11-10T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 5,
      userId: 1,
      name: 'Quỹ bảo hiểm sức khỏe',
      targetAmount: 20000000,
      currentAmount: 10000000,
      monthlyContribution: 2500000,
      interestRate: 4.5,
      targetDate: '2027-08-01',
      status: 'ACTIVE',
      createdAt: '2026-07-20T08:00:00.000Z',
      updatedAt: '2026-11-12T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 6,
      userId: 1,
      name: 'Mua xe máy mới',
      targetAmount: 45000000,
      currentAmount: 18000000,
      monthlyContribution: 3500000,
      interestRate: 5.0,
      targetDate: '2027-10-15',
      status: 'ACTIVE',
      createdAt: '2026-07-01T08:00:00.000Z',
      updatedAt: '2026-11-14T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 7,
      userId: 1,
      name: 'Đầu tư chứng chỉ quỹ',
      targetAmount: 50000000,
      currentAmount: 22000000,
      monthlyContribution: 4000000,
      interestRate: 7.0,
      targetDate: '2027-12-01',
      status: 'ACTIVE',
      createdAt: '2026-06-15T08:00:00.000Z',
      updatedAt: '2026-11-19T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 8,
      userId: 1,
      name: 'Sửa sang phòng làm việc',
      targetAmount: 18000000,
      currentAmount: 9000000,
      monthlyContribution: 3000000,
      interestRate: 2.5,
      targetDate: '2027-03-20',
      status: 'ACTIVE',
      createdAt: '2026-09-01T08:00:00.000Z',
      updatedAt: '2026-11-16T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 9,
      userId: 1,
      name: 'Quà Tết gia đình',
      targetAmount: 10000000,
      currentAmount: 7500000,
      monthlyContribution: 2500000,
      interestRate: 1.5,
      targetDate: '2027-01-25',
      status: 'ACTIVE',
      createdAt: '2026-10-05T08:00:00.000Z',
      updatedAt: '2026-11-21T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 10,
      userId: 1,
      name: 'Mua máy ảnh',
      targetAmount: 25000000,
      currentAmount: 5000000,
      monthlyContribution: 2500000,
      interestRate: 4.0,
      targetDate: '2027-09-01',
      status: 'ACTIVE',
      createdAt: '2026-10-12T08:00:00.000Z',
      updatedAt: '2026-11-22T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 11,
      userId: 1,
      name: 'Quỹ học tập nâng cao',
      targetAmount: 24000000,
      currentAmount: 12000000,
      monthlyContribution: 3000000,
      interestRate: 4.2,
      targetDate: '2027-05-30',
      status: 'ACTIVE',
      createdAt: '2026-08-01T08:00:00.000Z',
      updatedAt: '2026-11-23T08:00:00.000Z',
    ),
    const SavingGoalModel(
      id: 12,
      userId: 1,
      name: 'Dự phòng bảo trì xe',
      targetAmount: 8000000,
      currentAmount: 4000000,
      monthlyContribution: 1000000,
      interestRate: 3.0,
      targetDate: '2027-07-15',
      status: 'ACTIVE',
      createdAt: '2026-11-01T08:00:00.000Z',
      updatedAt: '2026-11-24T08:00:00.000Z',
    ),
  ];

  int _nextId = 13;

  List<SavingGoalModel> _filterByDate(int? month, int? year) {
    if (month != null && year != null) {
      final prefix = '$year-${month.toString().padLeft(2, '0')}';
      return _savings.where((s) => s.createdAt.startsWith(prefix)).toList();
    }
    return List.from(_savings);
  }

  @override
  Future<SavingPageResult> getSavingsPaged({
    int page = 1,
    int pageSize = 10,
    int? month,
    int? year,
    String? token,
  }) async {
    await Future.delayed(delay);
    final filtered = _filterByDate(month, year);
    final effectivePage = page < 1 ? 1 : page;
    final totalItems = filtered.length;
    final totalPages = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
    final start = (effectivePage - 1) * pageSize;

    final items = start >= totalItems
        ? <SavingGoalModel>[]
        : filtered.sublist(start, (start + pageSize).clamp(0, totalItems));

    return SavingPageResult(
      items: items,
      currentPage: effectivePage,
      totalPages: totalPages,
      totalItems: totalItems,
      hasMore: effectivePage < totalPages,
    );
  }

  @override
  Future<List<SavingGoalModel>> getSavings({
    int? page,
    int? month,
    int? year,
    String? token,
  }) async {
    if (page != null) {
      final res = await getSavingsPaged(
        page: page,
        month: month,
        year: year,
        token: token,
      );
      return res.items;
    }
    await Future.delayed(delay);
    return _filterByDate(month, year);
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
    String? targetDate,
    double? interestRate,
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
        interestRate: interestRate ?? 0.0,
        targetDate: targetDate?.trim() ?? '',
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
      targetDate: targetDate != null ? targetDate.trim() : old.targetDate,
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
