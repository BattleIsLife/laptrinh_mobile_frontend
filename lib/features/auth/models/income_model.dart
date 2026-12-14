class IncomeModel {
  final int id;
  final String amount;
  final String source;
  final String incomeType;
  final String transactionDate;
  final String? description;

  IncomeModel({
    required this.id,
    required this.amount,
    required this.source,
    required this.incomeType,
    required this.transactionDate,
    this.description,
  });

  factory IncomeModel.fromJson(Map<String, dynamic> json) {
    return IncomeModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      amount: json['amount']?.toString() ?? '0',
      source: json['source']?.toString() ?? '',
      incomeType: json['income_type']?.toString() ?? 'Khác',
      transactionDate: json['transaction_date']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'source': source,
      'income_type': incomeType,
      'transaction_date': transactionDate,
      'description': description,
    };
  }
}

class IncomeStructureItem {
  final String categoryName;
  final double rate;
  final double amount;

  const IncomeStructureItem({
    required this.categoryName,
    required this.rate,
    required this.amount,
  });
}

class IncomeStatisticModel {
  final String totalIncome;
  final List<IncomeChartPoint> chartData;
  final Map<String, String> structure;
  final List<IncomeStructureItem> structureItems;
  final double? previousMonthTotal;

  IncomeStatisticModel({
    required this.totalIncome,
    required this.chartData,
    required this.structure,
    this.structureItems = const [],
    this.previousMonthTotal,
  });

  factory IncomeStatisticModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final List<IncomeChartPoint> points = [];

    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map) {
          points.add(
            IncomeChartPoint.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    final totalVal =
        double.tryParse((json['total_income'] ?? '0').toString()) ?? 0.0;

    final rawStructure = json['structure'];
    final Map<String, String> structMap = {};
    final List<IncomeStructureItem> parsedItems = [];

    if (rawStructure is Map) {
      rawStructure.forEach((key, value) {
        final name = key.toString().trim();
        if (value is Map) {
          final rate = double.tryParse((value['rate'] ?? '0').toString()) ?? 0.0;
          final amt = double.tryParse((value['amount'] ?? '0').toString()) ??
              (totalVal * rate / 100);
          structMap[name] = rate.toString();
          parsedItems.add(
            IncomeStructureItem(
              categoryName: name,
              rate: rate,
              amount: amt,
            ),
          );
        } else {
          final rate = double.tryParse((value ?? '0').toString()) ?? 0.0;
          final amt = totalVal * rate / 100;
          structMap[name] = value?.toString() ?? '0';
          parsedItems.add(
            IncomeStructureItem(
              categoryName: name,
              rate: rate,
              amount: amt,
            ),
          );
        }
      });
    }

    final prevRaw = json['previous_month_total'] ?? json['prev_total_income'];
    final prevVal = prevRaw != null ? double.tryParse(prevRaw.toString()) : null;

    return IncomeStatisticModel(
      totalIncome: json['total_income']?.toString() ?? '0',
      chartData: points,
      structure: structMap,
      structureItems: parsedItems,
      previousMonthTotal: prevVal,
    );
  }
}

class IncomeChartPoint {
  final String amount;
  final String date;

  IncomeChartPoint({required this.amount, required this.date});

  factory IncomeChartPoint.fromJson(Map<String, dynamic> json) {
    return IncomeChartPoint(
      amount: json['amount']?.toString() ?? '0',
      date: json['date']?.toString() ?? '',
    );
  }
}