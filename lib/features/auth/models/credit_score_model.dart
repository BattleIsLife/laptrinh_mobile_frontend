class ScoreFactorModel {
  final String key;
  final String label;
  final double result;

  const ScoreFactorModel({
    required this.key,
    required this.label,
    required this.result,
  });

  factory ScoreFactorModel.fromJson(
    String key,
    Map<String, dynamic>? json,
  ) {
    if (json == null) {
      return ScoreFactorModel(key: key, label: _defaultLabel(key), result: 0);
    }

    final rawResult = json['result'];
    double parsedResult = 0;
    if (rawResult is num) {
      parsedResult = rawResult.toDouble();
    } else if (rawResult != null) {
      parsedResult = double.tryParse(rawResult.toString()) ?? 0;
    }

    return ScoreFactorModel(
      key: key,
      label: (json['label'] ?? _defaultLabel(key)).toString(),
      result: parsedResult,
    );
  }

  static String _defaultLabel(String key) {
    switch (key) {
      case 'payment':
        return 'Lịch sử thanh toán';
      case 'utilization':
        return 'Mức sử dụng tín dụng';
      case 'age':
        return 'Độ dài lịch sử tín dụng';
      case 'mix':
        return 'Đa dạng tín dụng';
      case 'new':
        return 'Tín dụng mới (trong 12 tháng)';
      default:
        return key;
    }
  }
}

class CreditScoreModel {
  final int? id;
  final int? userId;
  final int score;
  final String scoreTier;
  final String? modelVersion;
  final String? calculatedAt;
  final String? change;
  final List<ScoreFactorModel> breakdown;

  const CreditScoreModel({
    this.id,
    this.userId,
    required this.score,
    required this.scoreTier,
    this.modelVersion,
    this.calculatedAt,
    this.change,
    required this.breakdown,
  });

  factory CreditScoreModel.fromJson(Map<String, dynamic> json) {
    final breakdownMap = json['score_breakdown'] is Map
        ? Map<String, dynamic>.from(json['score_breakdown'] as Map)
        : <String, dynamic>{};

    const orderedKeys = ['payment', 'utilization', 'age', 'mix', 'new'];
    final factors = <ScoreFactorModel>[];

    for (final key in orderedKeys) {
      if (breakdownMap.containsKey(key)) {
        final itemMap = breakdownMap[key] is Map
            ? Map<String, dynamic>.from(breakdownMap[key] as Map)
            : null;
        factors.add(ScoreFactorModel.fromJson(key, itemMap));
      }
    }

    for (final entry in breakdownMap.entries) {
      if (!orderedKeys.contains(entry.key)) {
        final itemMap = entry.value is Map
            ? Map<String, dynamic>.from(entry.value as Map)
            : null;
        factors.add(ScoreFactorModel.fromJson(entry.key, itemMap));
      }
    }

    int parseInt(dynamic v, {int fallback = 0}) {
      if (v is int) return v;
      if (v is num) return v.round();
      if (v != null) return int.tryParse(v.toString()) ?? fallback;
      return fallback;
    }

    int? parseNullableInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.round();
      return int.tryParse(v.toString());
    }

    return CreditScoreModel(
      id: parseNullableInt(json['id']),
      userId: parseNullableInt(json['user_id']),
      score: parseInt(json['score']),
      scoreTier: (json['score_tier'] ?? '').toString(),
      modelVersion: json['model_version']?.toString(),
      calculatedAt: json['calculated_at']?.toString(),
      change: json['change']?.toString(),
      breakdown: factors,
    );
  }
}

class CreditRecommendationModel {
  final String target;
  final String title;
  final String content;
  final String type;
  final String priority;
  final bool isRead;

  const CreditRecommendationModel({
    required this.target,
    required this.title,
    required this.content,
    required this.type,
    required this.priority,
    required this.isRead,
  });

  factory CreditRecommendationModel.fromJson(Map<String, dynamic> json) {
    final rawRead = json['is_read'];
    final readBool = rawRead == true ||
        rawRead == 1 ||
        rawRead?.toString() == '1' ||
        rawRead?.toString().toLowerCase() == 'true';

    return CreditRecommendationModel(
      target: (json['target'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      priority: (json['priority'] ?? 'MEDIUM').toString(),
      isRead: readBool,
    );
  }
}

class IncompleteCreditDataException implements Exception {
  final String message;
  final Map<String, String> requiredData;

  const IncompleteCreditDataException({
    required this.message,
    required this.requiredData,
  });

  @override
  String toString() => message;
}