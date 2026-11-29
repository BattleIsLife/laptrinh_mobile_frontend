/// Model cho 1 chỉ số đơn lẻ (DTI, Saving Rate, Emergency Fund).
class HealthMetricModel {
  final double? result;
  final String message;

  const HealthMetricModel({
    this.result,
    required this.message,
  });

  factory HealthMetricModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HealthMetricModel(result: null, message: '');
    }
    return HealthMetricModel(
      result: _toNullableDouble(json['result']),
      message: json['message']?.toString() ?? '',
    );
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

/// Model cho chỉ số dòng tiền 3 tháng gần nhất (cashflow_recent).
class CashflowMetricModel {
  final List<double?> result;
  final String message;

  const CashflowMetricModel({
    required this.result,
    required this.message,
  });

  factory CashflowMetricModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const CashflowMetricModel(result: [], message: '');
    }
    final rawList = json['result'];
    final parsedList = <double?>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item == null) {
          parsedList.add(null);
        } else if (item is num) {
          parsedList.add(item.toDouble());
        } else {
          parsedList.add(double.tryParse(item.toString()));
        }
      }
    }
    return CashflowMetricModel(
      result: parsedList,
      message: json['message']?.toString() ?? '',
    );
  }
}

/// Model tổng hợp kết quả từ API GET /api/health_score.
class HealthScoreModel {
  final double? healthScore;
  final String message;
  final HealthMetricModel dti;
  final HealthMetricModel savingRate;
  final HealthMetricModel emergencyFundMonths;
  final CashflowMetricModel cashflowRecent;

  const HealthScoreModel({
    this.healthScore,
    required this.message,
    required this.dti,
    required this.savingRate,
    required this.emergencyFundMonths,
    required this.cashflowRecent,
  });

  factory HealthScoreModel.fromJson(Map<String, dynamic> json) {
    return HealthScoreModel(
      healthScore: HealthMetricModel._toNullableDouble(json['health_score']),
      message: json['message']?.toString() ?? '',
      dti: HealthMetricModel.fromJson(
        json['dti'] as Map<String, dynamic>?,
      ),
      savingRate: HealthMetricModel.fromJson(
        json['saving_rate'] as Map<String, dynamic>?,
      ),
      emergencyFundMonths: HealthMetricModel.fromJson(
        json['emergency_fund_months'] as Map<String, dynamic>?,
      ),
      cashflowRecent: CashflowMetricModel.fromJson(
        json['cashflow_recent'] as Map<String, dynamic>?,
      ),
    );
  }

  String get scoreStatusLabel {
    final score = healthScore;
    if (score == null) return 'Thiếu dữ liệu tính toán';
    if (score >= 80) return 'Sức khỏe tài chính Rất tốt';
    if (score >= 60) return 'Sức khỏe tài chính Khá ổn';
    if (score >= 40) return 'Cần cân đối lại tài chính';
    return 'Cảnh báo: Sức khỏe tài chính yếu';
  }
}
