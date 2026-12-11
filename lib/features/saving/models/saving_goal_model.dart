/// Model đại diện cho 1 Mục tiêu tiết kiệm theo API /api/savings.
class SavingGoalModel {
  final int id;
  final int userId;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final double monthlyContribution;
  final double interestRate;
  final String targetDate;
  final String status; // ACTIVE, COMPLETED, CANCELLED
  final String createdAt;
  final String updatedAt;

  const SavingGoalModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.monthlyContribution,
    required this.interestRate,
    required this.targetDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Tạo đối tượng từ JSON trả về của API.
  factory SavingGoalModel.fromJson(Map<String, dynamic> json) {
    return SavingGoalModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      name: json['name']?.toString() ?? '',
      targetAmount: _toDouble(json['target_amount']),
      currentAmount: _toDouble(json['current_amount']),
      monthlyContribution: _toDouble(json['monthly_contribution']),
      interestRate: _toDouble(json['interest_rate']),
      targetDate: json['target_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  double get progress {
    if (targetAmount <= 0) return 0;
    final ratio = currentAmount / targetAmount;
    return ratio > 1 ? 1.0 : ratio;
  }

  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return 'Hoàn thành';
      case 'CANCELLED':
        return 'Đã hủy';
      case 'ACTIVE':
      default:
        return 'Đang thực hiện';
    }
  }

  bool get isEmergency => targetDate.trim().isEmpty;

  String get shortTargetDate {
    if (targetDate.length >= 10) {
      return targetDate.substring(0, 10);
    }
    return targetDate;
  }
}
