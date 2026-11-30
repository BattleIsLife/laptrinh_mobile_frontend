/// Model cho 1 chỉ số đơn lẻ (DTI, Saving Rate, Emergency Fund).
class HealthMetricModel {
  final double? result;
  final String message;

  const HealthMetricModel({
    this.result,
    required this.message,
  });

  factory HealthMetricModel.fromJson(dynamic raw) {
    if (raw == null) {
      return const HealthMetricModel(result: null, message: '');
    }
    if (raw is Map<String, dynamic>) {
      return HealthMetricModel(
        result: _toNullableDouble(raw['result']),
        message: raw['message']?.toString() ?? '',
      );
    }
    return HealthMetricModel(
      result: _toNullableDouble(raw),
      message: '',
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

  factory CashflowMetricModel.fromJson(dynamic raw) {
    if (raw == null) {
      return const CashflowMetricModel(result: [], message: '');
    }
    if (raw is Map<String, dynamic>) {
      final rawList = raw['result'];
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
        message: raw['message']?.toString() ?? '',
      );
    }
    final singleValue = HealthMetricModel._toNullableDouble(raw);
    return CashflowMetricModel(
      result: singleValue != null ? [singleValue] : [],
      message: '',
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
    final recommendation = json['recommendation']?.toString() ?? '';
    final rawMessage = json['message']?.toString() ?? '';
    return HealthScoreModel(
      healthScore: HealthMetricModel._toNullableDouble(json['health_score']),
      message: recommendation.isNotEmpty ? recommendation : rawMessage,
      dti: HealthMetricModel.fromJson(json['dti']),
      savingRate: HealthMetricModel.fromJson(json['saving_rate']),
      emergencyFundMonths: HealthMetricModel.fromJson(
        json['emergency_fund_months'],
      ),
      cashflowRecent: CashflowMetricModel.fromJson(json['cashflow_recent']),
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
