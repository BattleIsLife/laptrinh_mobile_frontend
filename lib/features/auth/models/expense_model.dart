class ExpenseModel {
  final int id;
  final String name;
  final String amount;
  final String? categoryId;
  final String categoryName;
  final String transactionDate;
  final String? description;

  /// null khi API không trả về trường is_essential (vd: API danh sách).
  final bool? isEssential;

  const ExpenseModel({
    required this.id,
    this.name = '',
    required this.amount,
    this.categoryId,
    required this.categoryName,
    required this.transactionDate,
    this.description,
    this.isEssential,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    final essential = json['is_essential']?.toString().trim().toLowerCase();

    return ExpenseModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      name: (json['name'] ?? '').toString(),
      amount: (json['amount'] ?? '0').toString(),
      categoryId: json['category_id']?.toString(),
      categoryName: (json['category_name'] ?? '').toString(),
      transactionDate: (json['transaction_date'] ?? '').toString(),
      description: json['description']?.toString(),
      isEssential: essential == null
          ? null
          : essential == '1' || essential == 'true',
    );
  }
}

class ExpenseCategoryModel {
  final String id;
  final String name;

  const ExpenseCategoryModel({required this.id, required this.name});

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }
}

class ExpenseChartPoint {
  final String amount;
  final String date;

  const ExpenseChartPoint({required this.amount, required this.date});

  factory ExpenseChartPoint.fromJson(Map<String, dynamic> json) {
    return ExpenseChartPoint(
      amount: (json['amount'] ?? '0').toString(),
      date: (json['date'] ?? '').toString(),
    );
  }
}

class ExpenseStructureItem {
  final String categoryName;
  final double rate;
  final double amount;

  const ExpenseStructureItem({
    required this.categoryName,
    required this.rate,
    required this.amount,
  });
}

double _toDouble(dynamic raw) => double.tryParse('${raw ?? 0}') ?? 0;

class ExpenseStatisticModel {
  final String totalExpense;
  final List<ExpenseChartPoint> points;
  final List<ExpenseStructureItem> structure;
  final double essentialRate;
  final double essentialAmount;

  const ExpenseStatisticModel({
    this.totalExpense = '0',
    this.points = const [],
    this.structure = const [],
    this.essentialRate = 0,
    this.essentialAmount = 0,
  });

  factory ExpenseStatisticModel.fromJson(Map<String, dynamic> json) {
    final points = (json['data'] as List? ?? [])
        .whereType<Map>()
        .map((e) => ExpenseChartPoint.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final rawStructure = json['structure'];
    final structure = <ExpenseStructureItem>[];
    if (rawStructure is Map) {
      rawStructure.forEach((key, value) {
        if (value is! Map) return;
        structure.add(
          ExpenseStructureItem(
            categoryName: key.toString(),
            rate: _toDouble(value['rate']),
            amount: _toDouble(value['amount']),
          ),
        );
      });
    }

    // Backend thực tế trả 'essential_rate', tài liệu ghi 'essential'.
    // Giá trị có thể là {rate, amount} hoặc chỉ là một con số tỷ lệ.
    final essential = json['essential_rate'] ?? json['essential'];
    final total = _toDouble(json['total_expense']);
    final essentialRate = essential is Map
        ? _toDouble(essential['rate'])
        : _toDouble(essential);
    final essentialAmount = essential is Map && essential['amount'] != null
        ? _toDouble(essential['amount'])
        : total * essentialRate / 100;

    return ExpenseStatisticModel(
      totalExpense: (json['total_expense'] ?? '0').toString(),
      points: points,
      structure: structure,
      essentialRate: essentialRate,
      essentialAmount: essentialAmount,
    );
  }
}
