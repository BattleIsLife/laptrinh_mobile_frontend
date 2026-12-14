class BudgetModel {
  final int id;
  final String categoryId;
  final String categoryName;
  final String budgetAmount;
  final String spentAmount;
  final String remainingAmount;
  final double usagePercentage;
  final int transactionCount;
  final String status;
  final String? dailySafeAllowance;

  const BudgetModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.budgetAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercentage,
    required this.transactionCount,
    required this.status,
    this.dailySafeAllowance,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: _toInt(json['id']),
      categoryId: '${json['category_id'] ?? ''}',
      categoryName: '${json['category_name'] ?? 'Danh mục'}',
      budgetAmount: '${json['budget_amount'] ?? 0}',
      // API danh sách dùng spend_amount, API chi tiết dùng spent_amount.
      spentAmount:
          '${json['spent_amount'] ?? json['spend_amount'] ?? 0}',
      remainingAmount: '${json['remaining_amount'] ?? 0}',
      usagePercentage: _toDouble(json['usage_percentage']),
      transactionCount: _toInt(json['transaction_count']),
      status: '${json['status'] ?? 'An toàn'}',
      dailySafeAllowance: json['daily_safe_allowance'] == null
          ? null
          : '${json['daily_safe_allowance']}',
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  double get budgetValue => double.tryParse(budgetAmount) ?? 0;

  double get spentValue => double.tryParse(spentAmount) ?? 0;

  double get remainingValue => double.tryParse(remainingAmount) ?? 0;

  double? get dailySafeAllowanceValue {
    if (dailySafeAllowance == null) return null;
    return double.tryParse(dailySafeAllowance!);
  }
}

class BudgetSummary {
  final double totalBudget;
  final double totalSpent;
  final double totalRemaining;
  final double usagePercentage;
  final int budgetCount;
  final int normalCount;
  final int warningCount;
  final int exceededCount;
  final int daysRemaining;

  const BudgetSummary({
    this.totalBudget = 0,
    this.totalSpent = 0,
    this.totalRemaining = 0,
    this.usagePercentage = 0,
    this.budgetCount = 0,
    this.normalCount = 0,
    this.warningCount = 0,
    this.exceededCount = 0,
    this.daysRemaining = 0,
  });

  factory BudgetSummary.fromJson(
    Map<String, dynamic> json, {
    int daysRemaining = 0,
  }) {
    return BudgetSummary(
      totalBudget: _toDouble(json['total_budget']),
      totalSpent: _toDouble(json['total_spent']),
      totalRemaining: _toDouble(json['total_remaining']),
      usagePercentage: _toDouble(json['usage_percentage']),
      budgetCount: _toInt(json['budget_count']),
      normalCount: _toInt(json['normal_count']),
      warningCount: _toInt(json['warning_count']),
      exceededCount: _toInt(json['exceeded_count']),
      daysRemaining: daysRemaining,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse('$value') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }
}