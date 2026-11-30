import '../models/health_score_model.dart';
import 'health_score_service.dart';

/// Mock Service dùng để test màn hình Chấm điểm sức khỏe tài chính & Khuyến nghị
/// offline mà không cần bật Backend Node.js / Docker.
class MockHealthScoreService extends HealthScoreService {
  final Duration delay;

  MockHealthScoreService({this.delay = const Duration(milliseconds: 300)});

  @override
  Future<HealthScoreModel> getHealthScore({
    required int month,
    required int year,
    String? token,
  }) async {
    await Future.delayed(delay);

    // Giả lập thay đổi điểm & khuyến nghị theo tháng để dễ test UI các trạng thái
    if (month % 3 == 0) {
      return const HealthScoreModel(
        healthScore: 84.5,
        message:
            'Tình hình tài chính tháng này rất tích cực. Bạn nên duy trì tỷ lệ tiết kiệm hiện tại và cân nhắc phân bổ thêm vào kênh đầu tư dài hạn.',
        dti: HealthMetricModel(
          result: 18.0,
          message: 'Tỷ lệ nợ trên thu nhập (DTI) ở mức an toàn (< 30%).',
        ),
        savingRate: HealthMetricModel(
          result: 28.5,
          message: 'Tỷ lệ tiết kiệm tốt, vượt mục tiêu khuyến nghị 20%.',
        ),
        emergencyFundMonths: HealthMetricModel(
          result: 6.2,
          message: 'Quỹ dự phòng đạt chuẩn 6 tháng chi tiêu.',
        ),
        cashflowRecent: CashflowMetricModel(
          result: [4500000, 6200000, 7800000],
          message: 'Dòng tiền 3 tháng gần nhất dương và tăng trưởng ổn định.',
        ),
      );
    }

    if (month % 2 == 0) {
      return const HealthScoreModel(
        healthScore: 65.0,
        message:
            'Sức khỏe tài chính ở mức khá ổn. Nên tăng quỹ dự phòng lên đủ 6 tháng chi tiêu và hạn chế phát sinh thêm nợ ngắn hạn.',
        dti: HealthMetricModel(
          result: 32.0,
          message: 'Tỷ lệ nợ hơi cao (32%), cần ưu tiên trả bớt nợ lãi suất cao.',
        ),
        savingRate: HealthMetricModel(
          result: 15.0,
          message: 'Tỷ lệ tiết kiệm đạt 15%, nên nâng lên tối thiểu 20%.',
        ),
        emergencyFundMonths: HealthMetricModel(
          result: 3.5,
          message: 'Quỹ dự phòng mới đáp ứng 3.5 tháng chi tiêu.',
        ),
        cashflowRecent: CashflowMetricModel(
          result: [2500000, 1800000, 3100000],
          message: 'Dòng tiền dương nhưng còn biến động giữa các tháng.',
        ),
      );
    }

    return const HealthScoreModel(
      healthScore: 38.0,
      message:
          'Cảnh báo: Chi tiêu và nghĩa vụ nợ đang chiếm phần lớn thu nhập. Khuyến nghị cắt giảm chi tiêu không thiết yếu và lập kế hoạch trả nợ ngay.',
      dti: HealthMetricModel(
        result: 48.0,
        message: 'Tỷ lệ nợ/thu nhập ở mức báo động (> 40%).',
      ),
      savingRate: HealthMetricModel(
        result: 4.5,
        message: 'Tỷ lệ tiết kiệm rất thấp, dễ hụt ngân sách khi có biến cố.',
      ),
      emergencyFundMonths: HealthMetricModel(
        result: 1.0,
        message: 'Quỹ dự phòng chỉ đủ khoảng 1 tháng, cần bổ sung gấp.',
      ),
      cashflowRecent: CashflowMetricModel(
        result: [1200000, -500000, -1100000],
        message: 'Dòng tiền có dấu hiệu âm trong 2 tháng gần đây.',
      ),
    );
  }
}
