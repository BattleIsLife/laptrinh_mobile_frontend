class Debt {
  final String id;
  final String userId;
  final String lenderName;
  final String debtType;
  final double totalAmount;
  final double remainingAmount;
  final double? creditLimit;
  final double monthlyPayment;
  final double interestRate;
  final DateTime startDate;
  final DateTime? endDate;
  final int dueDayOfMonth;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  Debt({
    required this.id,
    required this.userId,
    required this.lenderName,
    required this.debtType,
    required this.totalAmount,
    required this.remainingAmount,
    this.creditLimit,
    required this.monthlyPayment,
    required this.interestRate,
    required this.startDate,
    this.endDate,
    required this.dueDayOfMonth,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  //kiểm tra đã tất toán chưa
  bool get isSettled =>
      status.toUpperCase() == 'SETTLED' || remainingAmount <= 0;
  // số tiền gốc đã trả
  double get paidAmount => (totalAmount - remainingAmount).clamp(
    0.0,
    totalAmount,
  ); //clamp dùng để giới hạn từ 0.0 đến 1.0
  //tỷ lệ đã trả
  double get paidProgress =>
      totalAmount > 0 ? (paidAmount / totalAmount).clamp(0.0, 1.0) : 0.0;
  // Phần trăm hiển thị số nguyên (VD: 25%)
  int get paidPercentage => (paidProgress * 100).round();
  // Tổng số tháng của hợp đồng (VD: 36 tháng)
  int get totalMonths {
    if (endDate == null) return 0;
    return ((endDate!.year - startDate.year) * 12 +
            endDate!.month -
            startDate.month)
        .clamp(1, 999);
  }

  int get remainingMonths {
    if (isSettled || endDate == null) return 0;
    final now = DateTime.now();
    if (!endDate!.isAfter(now)) return 0;

    final months =
        (endDate!.year - now.year) * 12 + (endDate!.month - now.month);
    return months.clamp(0, 999);
  }

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      lenderName: json['lender_name'] ?? '',
      debtType: json['debt_type'] ?? '',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      remainingAmount:
          double.tryParse(json['remaining_amount'].toString()) ?? 0.0,
      creditLimit: json['credit_limit'] != null
          ? double.tryParse(json['credit_limit'].toString())
          : null,
      monthlyPayment:
          double.tryParse(json['monthly_payment'].toString()) ?? 0.0,
      interestRate: double.tryParse(json['interest_rate'].toString()) ?? 0.0,
      startDate: DateTime.parse(json['start_date']).toLocal(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'].toString()).toLocal()
          : null,
      dueDayOfMonth: int.tryParse(json['due_day_of_month'].toString()) ?? 1,
      status: json['status'] ?? 'active',
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      updatedAt: DateTime.parse(json['updated_at']).toLocal(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'lender_name': lenderName,
      'debt_type': debtType,
      'total_amount': totalAmount,
      'remaining_amount': remainingAmount,
      'credit_limit': creditLimit,
      'monthly_payment': monthlyPayment,
      'interest_rate': interestRate,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'due_day_of_month': dueDayOfMonth,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toAdd() {
    return {
      'lender_name': lenderName,
      'debt_type': debtType,
      'total_amount': totalAmount.toStringAsFixed(2),
      'remaining_amount': remainingAmount.toStringAsFixed(2),
      'monthly_payment': monthlyPayment.toStringAsFixed(2),
      'interest_rate': interestRate.toStringAsFixed(2),
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate?.toIso8601String().split('T').first,
      'due_day_of_month': dueDayOfMonth,
    };
  }
}
