class Finance {
  final double net_cash_flow;
  final double total_income;
  final double total_expense;
  final double saving_rate;
  final double debt_active;
  final double total_remaining_amount;
  final double total_saving;
  final double saving;
  final double total_asset;
  final double asset;

  Finance({
    required this.net_cash_flow,
    required this.total_income,
    required this.total_expense,
    required this.saving_rate,
    required this.debt_active,
    required this.total_remaining_amount,
    required this.total_saving,
    required this.saving,
    required this.total_asset,
    required this.asset,
  });

  factory Finance.fromJson(Map<String, dynamic> json) {
    return Finance(
      net_cash_flow:
          double.tryParse(
            (json['net_cash_flow'] ?? json['netCashFlow'])?.toString() ?? '',
          ) ??
          0.0,
      total_income:
          double.tryParse(json['total_income']?.toString() ?? '') ?? 0.0,
      total_expense:
          double.tryParse(json['total_expense']?.toString() ?? '') ?? 0.0,
      saving_rate:
          double.tryParse(json['saving_rate']?.toString() ?? '') ?? 0.0,
      debt_active:
          double.tryParse(json['debt_active']?.toString() ?? '') ?? 0.0,
      total_remaining_amount:
          double.tryParse(json['total_remaining_amount']?.toString() ?? '') ??
          0.0,
      total_saving:
          double.tryParse(json['total_saving']?.toString() ?? '') ?? 0.0,
      saving: double.tryParse(json['saving']?.toString() ?? '') ?? 0.0,
      total_asset:
          double.tryParse(json['total_asset']?.toString() ?? '') ??
          0.0, //? để kiểm tra null không nếu null thì trả null tránh lỗi
      asset: double.tryParse(json['asset']?.toString() ?? '') ?? 0.0,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'netCashFlow': net_cash_flow,
      'total_income': total_income,
      'total_expense': total_expense,
      'saving_rate': saving_rate,
      'debt_active': debt_active,
      'total_remaining_amount': total_remaining_amount,
      'total_saving': total_saving,
      'saving': saving,
      'total_asset': total_asset,
      'asset': asset,
    };
  }
}
