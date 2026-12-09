import '../models/health_score_model.dart';
import 'health_score_service.dart';

/// Mock Service dùng để test màn hình Chấm điểm sức khỏe tài chính,
/// Lịch sử đánh giá & Khuyến nghị offline.
class MockHealthScoreService extends HealthScoreService {
  final Duration delay;

  MockHealthScoreService({this.delay = const Duration(milliseconds: 300)});

  final List<HealthScoreModel> _records = [
    HealthScoreModel(
      id: 5,
      healthScore: 79.5,
      title: 'Tình hình chấm điểm sức khỏe tài chính ngày 05-12-2026 - Ổn định',
      message:
          'Điểm sức khỏe tài chính của bạn đạt 80/100, ở mức ổn định (rủi ro thấp). Nhìn chung tình hình tài chính đang đi đúng hướng, tuy nhiên bạn vẫn có thể rà soát thêm các chỉ số thành phần để tối ưu tỷ lệ tiết kiệm và quỹ dự phòng.',
      riskLevel: 'LOW',
      priorityLevel: 'LOW',
      calculatedAt: DateTime(2026, 12, 5, 10, 10, 7),
      dti: const HealthMetricModel(
        result: 18.57,
        message:
            'Tỷ lệ nghĩa vụ nợ so với thu nhập đang ở mức tốt. Tiếp tục duy trì kế hoạch thanh toán và hạn chế phát sinh khoản nợ không cần thiết.',
      ),
      savingRate: const HealthMetricModel(
        result: 0.72,
        message:
            'Phần thu nhập còn lại sau chi tiêu tương đối thấp. Hãy xác định các khoản chi không thiết yếu và cân nhắc điều chỉnh ngân sách.',
      ),
      emergencyFundMonths: const HealthMetricModel(
        result: 47.24,
        message:
            'Quỹ dự phòng hiện tại có khả năng đáp ứng chi phí thiết yếu trong ít nhất 6 tháng. Hãy tiếp tục duy trì và bảo toàn khoản dự phòng này.',
      ),
      cashflowRecent: const CashflowMetricModel(
        result: [25050000, 17600000, 20700000],
        message:
            'Dòng tiền của bạn đang duy trì ổn định trong 3 tháng gần nhất. Hãy tiếp tục theo dõi thu nhập và chi tiêu để duy trì trạng thái này.',
      ),
    ),
    HealthScoreModel(
      id: 4,
      healthScore: 65.0,
      title: 'Tình hình chấm điểm sức khỏe tài chính ngày 01-11-2026 - Trung bình',
      message:
          'Điểm sức khỏe tài chính của bạn đạt 65/100, ở mức trung bình (rủi ro trung bình). Một số khía cạnh tài chính cần được theo dõi sát sao hơn.',
      riskLevel: 'MEDIUM',
      priorityLevel: 'MEDIUM',
      calculatedAt: DateTime(2026, 11, 1, 9, 30, 0),
      dti: const HealthMetricModel(
        result: 32.0,
        message: 'Tỷ lệ nợ hơi cao (32%), cần ưu tiên trả bớt nợ lãi suất cao.',
      ),
      savingRate: const HealthMetricModel(
        result: 15.0,
        message: 'Tỷ lệ tiết kiệm đạt 15%, nên nâng lên tối thiểu 20%.',
      ),
      emergencyFundMonths: const HealthMetricModel(
        result: 3.5,
        message: 'Quỹ dự phòng mới đáp ứng 3.5 tháng chi tiêu.',
      ),
      cashflowRecent: const CashflowMetricModel(
        result: [2500000, 1800000, 3100000],
        message: 'Dòng tiền dương nhưng còn biến động giữa các tháng.',
      ),
    ),
    HealthScoreModel(
      id: 3,
      healthScore: 30.0,
      title: 'Tình hình chấm điểm sức khỏe tài chính ngày 01-10-2026 - Cảnh báo',
      message:
          'Điểm sức khỏe tài chính của bạn đạt 30/100, đang ở mức cảnh báo (rủi ro cao). Hãy ưu tiên cắt giảm chi tiêu không thiết yếu và ổn định dòng tiền.',
      riskLevel: 'HIGH',
      priorityLevel: 'HIGH',
      calculatedAt: DateTime(2026, 10, 1, 8, 15, 0),
      dti: const HealthMetricModel(
        result: 48.0,
        message: 'Tỷ lệ nợ/thu nhập ở mức báo động (> 40%).',
      ),
      savingRate: const HealthMetricModel(
        result: 4.5,
        message: 'Tỷ lệ tiết kiệm rất thấp, dễ hụt ngân sách khi có biến cố.',
      ),
      emergencyFundMonths: const HealthMetricModel(
        result: 0.8,
        message: 'Quỹ dự phòng chỉ đủ dưới 1 tháng, cần bổ sung gấp.',
      ),
      cashflowRecent: const CashflowMetricModel(
        result: [1200000, -500000, -1100000],
        message: 'Dòng tiền có dấu hiệu âm trong 2 tháng gần đây.',
      ),
    ),
  ];

  @override
  Future<List<HealthScoreHistoryItem>> getHealthScoreHistory({
    String? token,
  }) async {
    await Future.delayed(delay);
    return _records
        .map(
          (r) => HealthScoreHistoryItem(
            id: r.id ?? 0,
            userId: 1,
            score: r.healthScore,
            riskLevel: r.riskLevel,
            priority: r.priorityLevel,
            calculatedAt: r.calculatedAt,
          ),
        )
        .toList();
  }

  @override
  Future<HealthScoreModel> getHealthScoreDetail({
    required int healthScoreId,
    String? token,
  }) async {
    await Future.delayed(delay);
    return _records.firstWhere(
      (r) => r.id == healthScoreId,
      orElse: () => _records.first,
    );
  }

  @override
  Future<HealthScoreModel> getHealthScore({
    required int month,
    required int year,
    String? token,
  }) async {
    await Future.delayed(delay);
    final nextId = (_records.isEmpty ? 1 : (_records.first.id ?? 0) + 1);
    final now = DateTime.now();
    final created = HealthScoreModel(
      id: nextId,
      healthScore: 84.5,
      title:
          'Tình hình chấm điểm sức khỏe tài chính ngày ${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year} - Rất tốt',
      message:
          'Điểm sức khỏe tài chính của bạn đạt 85/100, ở mức rất tốt (rủi ro thấp). Các chỉ số về nợ, tiết kiệm, dòng tiền và quỹ dự phòng đang được kiểm soát hiệu quả.',
      riskLevel: 'LOW',
      priorityLevel: 'LOW',
      calculatedAt: now,
      dti: const HealthMetricModel(
        result: 15.0,
        message: 'Tỷ lệ nghĩa vụ nợ so với thu nhập đang ở mức tốt.',
      ),
      savingRate: const HealthMetricModel(
        result: 28.5,
        message: 'Bạn đang duy trì tỷ lệ tiết kiệm tốt.',
      ),
      emergencyFundMonths: const HealthMetricModel(
        result: 6.2,
        message:
            'Quỹ dự phòng hiện tại có khả năng đáp ứng chi phí thiết yếu trong ít nhất 6 tháng.',
      ),
      cashflowRecent: const CashflowMetricModel(
        result: [4500000, 6200000, 7800000],
        message: 'Dòng tiền của bạn đang duy trì ổn định trong 3 tháng gần nhất.',
      ),
    );
    _records.insert(0, created);
    return created;
  }
}
