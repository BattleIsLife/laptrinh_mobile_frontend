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

/// Mức độ ưu tiên khuyến nghị theo tài liệu API Health Score.
enum HealthRecommendationPriority {
  high,
  medium,
  low,
  info,
  positive,
}

extension HealthRecommendationPriorityX on HealthRecommendationPriority {
  String get label {
    switch (this) {
      case HealthRecommendationPriority.high:
        return 'Cao';
      case HealthRecommendationPriority.medium:
        return 'Trung bình';
      case HealthRecommendationPriority.low:
        return 'Thấp';
      case HealthRecommendationPriority.info:
        return 'Thông tin';
      case HealthRecommendationPriority.positive:
        return 'Tích cực';
    }
  }

  int get sortOrder {
    switch (this) {
      case HealthRecommendationPriority.high:
        return 0;
      case HealthRecommendationPriority.medium:
        return 1;
      case HealthRecommendationPriority.low:
        return 2;
      case HealthRecommendationPriority.info:
        return 3;
      case HealthRecommendationPriority.positive:
        return 4;
    }
  }
}

/// Khuyến nghị tài chính cho từng chỉ số.
class HealthRecommendation {
  final String ruleCode;
  final String category;
  final HealthRecommendationPriority priority;
  final int? score;
  final String message;

  const HealthRecommendation({
    required this.ruleCode,
    required this.category,
    required this.priority,
    required this.score,
    required this.message,
  });
}

/// Một bản ghi tóm tắt trong lịch sử chấm điểm sức khỏe tài chính
/// từ API GET `/api/users/health_score`.
class HealthScoreHistoryItem {
  final int id;
  final int userId;
  final double? score;
  final String? riskLevel;
  final String? priority;
  final double? savingsScore;
  final double? debtScore;
  final double? cashflowScore;
  final double? stabilityScore;
  final DateTime? calculatedAt;

  const HealthScoreHistoryItem({
    required this.id,
    required this.userId,
    this.score,
    this.riskLevel,
    this.priority,
    this.savingsScore,
    this.debtScore,
    this.cashflowScore,
    this.stabilityScore,
    this.calculatedAt,
  });

  factory HealthScoreHistoryItem.fromJson(Map<String, dynamic> json) {
    return HealthScoreHistoryItem(
      id: (json['id'] is num)
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      userId: (json['user_id'] is num)
          ? (json['user_id'] as num).toInt()
          : int.tryParse(json['user_id']?.toString() ?? '') ?? 0,
      score: HealthMetricModel._toNullableDouble(json['score']),
      riskLevel: json['risk_level']?.toString(),
      priority: json['priority']?.toString(),
      savingsScore: HealthMetricModel._toNullableDouble(json['savings_score']),
      debtScore: HealthMetricModel._toNullableDouble(json['debt_score']),
      cashflowScore: HealthMetricModel._toNullableDouble(json['cashflow_score']),
      stabilityScore:
          HealthMetricModel._toNullableDouble(json['stability_score']),
      calculatedAt: DateTime.tryParse(json['calculated_at']?.toString() ?? ''),
    );
  }

  String get formattedDate {
    final dt = calculatedAt?.toLocal();
    if (dt == null) return 'Không rõ thời gian';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }

  String get scoreStatusLabel => HealthScoreModel.statusLabelForScore(score);
}

/// Model tổng hợp kết quả từ API POST/GET `/api/users/health_score`.
class HealthScoreModel {
  final int? id;
  final double? healthScore;
  final String title;
  final String message;
  final String? riskLevel;
  final String? priorityLevel;
  final DateTime? calculatedAt;
  final double? dtiScore;
  final double? savingRateScore;
  final double? emergencyFundScore;
  final double? cashflowScore;
  final HealthMetricModel dti;
  final HealthMetricModel savingRate;
  final HealthMetricModel emergencyFundMonths;
  final CashflowMetricModel cashflowRecent;

  const HealthScoreModel({
    this.id,
    this.healthScore,
    this.title = '',
    required this.message,
    this.riskLevel,
    this.priorityLevel,
    this.calculatedAt,
    this.dtiScore,
    this.savingRateScore,
    this.emergencyFundScore,
    this.cashflowScore,
    required this.dti,
    required this.savingRate,
    required this.emergencyFundMonths,
    required this.cashflowRecent,
  });

  factory HealthScoreModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final Map<String, dynamic> payload =
        rawData is Map<String, dynamic> ? rawData : json;

    final rawBreakdown = payload['score_breakdown'];
    final Map<String, dynamic>? breakdown =
        rawBreakdown is Map<String, dynamic> ? rawBreakdown : null;

    final content = payload['content']?.toString().trim() ?? '';
    final recommendation = payload['recommendation']?.toString().trim() ?? '';
    final rawMessage = payload['message']?.toString().trim() ?? '';
    final resolvedMessage = content.isNotEmpty
        ? content
        : (recommendation.isNotEmpty ? recommendation : rawMessage);

    return HealthScoreModel(
      id: (payload['id'] is num)
          ? (payload['id'] as num).toInt()
          : int.tryParse(payload['id']?.toString() ?? ''),
      healthScore: HealthMetricModel._toNullableDouble(
        payload['score'] ?? payload['health_score'],
      ),
      title: payload['title']?.toString().trim() ?? '',
      message: resolvedMessage,
      riskLevel: (payload['risk_level'] ?? payload['risk'])?.toString(),
      priorityLevel:
          (payload['priority'] ?? payload['prority'])?.toString(),
      calculatedAt:
          DateTime.tryParse(payload['calculated_at']?.toString() ?? ''),
      dtiScore: HealthMetricModel._toNullableDouble(
        payload['debt_score'] ?? (payload['dti'] is num ? payload['dti'] : null),
      ),
      savingRateScore: HealthMetricModel._toNullableDouble(
        payload['savings_score'] ??
            (payload['saving_rate'] is num ? payload['saving_rate'] : null),
      ),
      emergencyFundScore: HealthMetricModel._toNullableDouble(
        payload['stability_score'] ??
            (payload['emergency_fund_months'] is num
                ? payload['emergency_fund_months']
                : null),
      ),
      cashflowScore: HealthMetricModel._toNullableDouble(
        payload['cashflow_score'] ??
            (payload['cashflow_recent'] is num
                ? payload['cashflow_recent']
                : null),
      ),
      dti: HealthMetricModel.fromJson(
        breakdown != null ? breakdown['dti'] : payload['dti'],
      ),
      savingRate: HealthMetricModel.fromJson(
        breakdown != null ? breakdown['saving_rate'] : payload['saving_rate'],
      ),
      emergencyFundMonths: HealthMetricModel.fromJson(
        breakdown != null
            ? breakdown['emergency_fund_months']
            : payload['emergency_fund_months'],
      ),
      cashflowRecent: CashflowMetricModel.fromJson(
        breakdown != null
            ? breakdown['cashflow_recent']
            : payload['cashflow_recent'],
      ),
    );
  }

  /// Đánh giá chỉ số DTI
  HealthRecommendation evaluateDti() {
    final val = dti.result;
    final String ruleCode;
    final HealthRecommendationPriority priority;
    final int? score;
    final String fallbackMessage;

    if (val == null) {
      ruleCode = 'DEBT06';
      priority = HealthRecommendationPriority.info;
      score = null;
      fallbackMessage =
          'Hệ thống chưa đủ dữ liệu thu nhập hoặc nghĩa vụ trả nợ để đánh giá DTI. Vui lòng cập nhật thông tin tài chính.';
    } else if (val == 0) {
      ruleCode = 'DEBT01';
      priority = HealthRecommendationPriority.positive;
      score = 100;
      fallbackMessage =
          'Bạn hiện không có nghĩa vụ thanh toán nợ hàng tháng được ghi nhận. Hãy tiếp tục duy trì khả năng quản lý tài chính hiện tại.';
    } else if (val <= 20) {
      ruleCode = 'DEBT02';
      priority = HealthRecommendationPriority.low;
      score = 90;
      fallbackMessage =
          'Tỷ lệ nghĩa vụ nợ so với thu nhập đang ở mức tốt. Tiếp tục duy trì kế hoạch thanh toán và hạn chế phát sinh khoản nợ không cần thiết.';
    } else if (val <= 35) {
      ruleCode = 'DEBT03';
      priority = HealthRecommendationPriority.medium;
      score = 70;
      fallbackMessage =
          'Nghĩa vụ thanh toán nợ đang chiếm một phần đáng kể trong thu nhập. Hãy theo dõi các khoản nợ và cân đối ngân sách hàng tháng.';
    } else if (val <= 50) {
      ruleCode = 'DEBT04';
      priority = HealthRecommendationPriority.high;
      score = 40;
      fallbackMessage =
          'Áp lực trả nợ đang tương đối lớn. Hãy rà soát các khoản nợ, ưu tiên những khoản có chi phí lãi vay cao và hạn chế vay thêm.';
    } else {
      ruleCode = 'DEBT05';
      priority = HealthRecommendationPriority.high;
      score = 10;
      fallbackMessage =
          'Phần lớn thu nhập đang được sử dụng cho nghĩa vụ trả nợ. Hãy lập kế hoạch giảm áp lực nợ, xem xét điều chỉnh chi tiêu và tránh phát sinh thêm nghĩa vụ tài chính.';
    }

    return HealthRecommendation(
      ruleCode: ruleCode,
      category: 'DTI - Nghĩa vụ trả nợ',
      priority: priority,
      score: score,
      message: dti.message.trim().isNotEmpty ? dti.message : fallbackMessage,
    );
  }

  /// Đánh giá chỉ số Saving Rate theo mục 3 & 4.2
  HealthRecommendation evaluateSavingRate() {
    final val = savingRate.result;
    final String ruleCode;
    final HealthRecommendationPriority priority;
    final int? score;
    final String fallbackMessage;

    if (val == null) {
      ruleCode = 'SAVE06';
      priority = HealthRecommendationPriority.info;
      score = null;
      fallbackMessage =
          'Hệ thống chưa có đủ dữ liệu thu nhập hoặc chi tiêu để xác định tỷ lệ tiết kiệm.';
    } else if (val > 35) {
      ruleCode = 'SAVE01';
      priority = HealthRecommendationPriority.positive;
      score = 100;
      fallbackMessage =
          'Khả năng tiết kiệm hiện tại rất tốt. Hãy tiếp tục duy trì ngân sách và phân bổ khoản tiết kiệm phù hợp với các mục tiêu tài chính.';
    } else if (val >= 20) {
      ruleCode = 'SAVE02';
      priority = HealthRecommendationPriority.low;
      score = 85;
      fallbackMessage =
          'Bạn đang duy trì tỷ lệ tiết kiệm tốt. Tiếp tục theo dõi thu nhập và chi tiêu để giữ mức tiết kiệm ổn định.';
    } else if (val >= 10) {
      ruleCode = 'SAVE03';
      priority = HealthRecommendationPriority.medium;
      score = 60;
      fallbackMessage =
          'Tỷ lệ tiết kiệm ở mức khá nhưng vẫn có thể cải thiện. Hãy rà soát các khoản chi tiêu và đặt mục tiêu tiết kiệm hàng tháng.';
    } else if (val > 0) {
      ruleCode = 'SAVE04';
      priority = HealthRecommendationPriority.high;
      score = 30;
      fallbackMessage =
          'Phần thu nhập còn lại sau chi tiêu tương đối thấp. Hãy xác định các khoản chi không thiết yếu và cân nhắc điều chỉnh ngân sách.';
    } else {
      ruleCode = 'SAVE05';
      priority = HealthRecommendationPriority.high;
      score = 0;
      fallbackMessage =
          'Chi tiêu đang bằng hoặc vượt thu nhập. Hãy rà soát các khoản chi, xác định nguyên nhân thâm hụt và xây dựng kế hoạch cân đối tài chính.';
    }

    return HealthRecommendation(
      ruleCode: ruleCode,
      category: 'Tỷ lệ tiết kiệm (Saving Rate)',
      priority: priority,
      score: score,
      message: savingRate.message.trim().isNotEmpty
          ? savingRate.message
          : fallbackMessage,
    );
  }

  /// Đánh giá chỉ số Cashflow 3 tháng gần nhất
  HealthRecommendation evaluateCashflow() {
    final values = cashflowRecent.result;
    final hasEnoughData =
        values.length >= 3 && values.take(3).every((v) => v != null);

    final String ruleCode;
    final HealthRecommendationPriority priority;
    final int? score;
    final String fallbackMessage;

    if (!hasEnoughData) {
      ruleCode = 'CASH05';
      priority = HealthRecommendationPriority.info;
      score = null;
      fallbackMessage =
          'Hệ thống chưa có đủ dữ liệu thu nhập và chi tiêu trong 3 tháng gần nhất để đánh giá tính ổn định của dòng tiền.';
    } else {
      final positiveMonths = values.take(3).where((v) => v! > 0).length;
      if (positiveMonths == 3) {
        ruleCode = 'CASH01';
        priority = HealthRecommendationPriority.positive;
        score = 100;
        fallbackMessage =
            'Dòng tiền của bạn đang duy trì ổn định trong 3 tháng gần nhất. Hãy tiếp tục theo dõi thu nhập và chi tiêu để duy trì trạng thái này.';
      } else if (positiveMonths == 2) {
        ruleCode = 'CASH02';
        priority = HealthRecommendationPriority.medium;
        score = 70;
        fallbackMessage =
            'Dòng tiền nhìn chung khá ổn định nhưng vẫn có tháng phát sinh thâm hụt. Hãy xác định nguyên nhân và điều chỉnh kế hoạch chi tiêu.';
      } else if (positiveMonths == 1) {
        ruleCode = 'CASH03';
        priority = HealthRecommendationPriority.high;
        score = 40;
        fallbackMessage =
            'Dòng tiền chưa ổn định, chỉ có một tháng ghi nhận thặng dư. Hãy rà soát những tháng thâm hụt và xây dựng ngân sách phù hợp hơn.';
      } else {
        ruleCode = 'CASH04';
        priority = HealthRecommendationPriority.high;
        score = 0;
        fallbackMessage =
            'Thu nhập chưa đủ bù đắp chi tiêu trong cả 3 tháng gần nhất. Hãy ưu tiên cân đối ngân sách, xem xét các khoản chi thiết yếu và tìm cách cải thiện nguồn thu nếu phù hợp.';
      }
    }

    return HealthRecommendation(
      ruleCode: ruleCode,
      category: 'Dòng tiền 3 tháng gần nhất',
      priority: priority,
      score: score,
      message: cashflowRecent.message.trim().isNotEmpty
          ? cashflowRecent.message
          : fallbackMessage,
    );
  }

  /// Đánh giá Quỹ dự phòng khẩn cấp
  HealthRecommendation evaluateEmergencyFund() {
    final val = emergencyFundMonths.result;
    final String ruleCode;
    final HealthRecommendationPriority priority;
    final int? score;
    final String fallbackMessage;

    if (val == null) {
      ruleCode = 'EMG06';
      priority = HealthRecommendationPriority.info;
      score = null;
      fallbackMessage =
          'Hệ thống chưa có đủ dữ liệu về số tiền tiết kiệm dành cho quỹ khẩn cấp hoặc chi phí thiết yếu hàng tháng.';
    } else if (val >= 6) {
      ruleCode = 'EMG01';
      priority = HealthRecommendationPriority.positive;
      score = 100;
      fallbackMessage =
          'Quỹ dự phòng hiện tại có khả năng đáp ứng chi phí thiết yếu trong ít nhất 6 tháng. Hãy tiếp tục duy trì và bảo toàn khoản dự phòng này.';
    } else if (val >= 3) {
      ruleCode = 'EMG02';
      priority = HealthRecommendationPriority.low;
      score = 85;
      fallbackMessage =
          'Quỹ dự phòng đang ở mức tương đối an toàn. Hãy tiếp tục tích lũy để nâng cao khả năng ứng phó với các tình huống bất ngờ.';
    } else if (val >= 1) {
      ruleCode = 'EMG03';
      priority = HealthRecommendationPriority.medium;
      score = 50;
      fallbackMessage =
          'Quỹ dự phòng hiện chưa đạt mức mục tiêu. Hãy xây dựng kế hoạch tích lũy định kỳ để tăng số tháng có thể duy trì chi phí thiết yếu.';
    } else if (val > 0) {
      ruleCode = 'EMG04';
      priority = HealthRecommendationPriority.high;
      score = 20;
      fallbackMessage =
          'Quỹ dự phòng còn thấp so với chi phí thiết yếu. Hãy ưu tiên dành một phần thu nhập phù hợp để xây dựng khoản dự phòng.';
    } else {
      ruleCode = 'EMG05';
      priority = HealthRecommendationPriority.high;
      score = 0;
      fallbackMessage =
          'Bạn chưa có khoản dự phòng được ghi nhận. Hãy bắt đầu xây dựng quỹ khẩn cấp bằng những khoản tích lũy nhỏ, phù hợp với khả năng tài chính.';
    }

    return HealthRecommendation(
      ruleCode: ruleCode,
      category: 'Quỹ dự phòng khẩn cấp',
      priority: priority,
      score: score,
      message: emergencyFundMonths.message.trim().isNotEmpty
          ? emergencyFundMonths.message
          : fallbackMessage,
    );
  }

  /// Sinh danh sách khuyến nghị từng chỉ số theo quy tắc API,
  /// sắp xếp theo mức độ ưu tiên và thứ tự trọng yếu:
  /// 1. Quỹ dự phòng -> 2. DTI -> 3. Dòng tiền -> 4. Tỷ lệ tiết kiệm.
  List<HealthRecommendation> generateRecommendations() {
    final list = [
      evaluateEmergencyFund(),
      evaluateDti(),
      evaluateCashflow(),
      evaluateSavingRate(),
    ];
    list.sort((a, b) => a.priority.sortOrder.compareTo(b.priority.sortOrder));
    return list;
  }

  /// Mức độ ưu tiên của khuyến nghị tổng hợp (mục 4.5).
  HealthRecommendationPriority get generalPriority {
    final raw = (priorityLevel ?? riskLevel)?.toUpperCase();
    if (raw == 'HIGH') return HealthRecommendationPriority.high;
    if (raw == 'MEDIUM') return HealthRecommendationPriority.medium;
    if (raw == 'LOW') return HealthRecommendationPriority.low;

    final score = healthScore;
    if (score == null) return HealthRecommendationPriority.info;
    if (score >= 66) return HealthRecommendationPriority.low;
    if (score >= 33) return HealthRecommendationPriority.medium;
    return HealthRecommendationPriority.high;
  }

  /// Tiêu đề cho khuyến nghị tổng hợp.
  String get generalRecommendationTitle {
    if (title.isNotEmpty) return title;
    return 'Đánh giá tổng hợp - $scoreStatusLabel';
  }

  /// Nội dung khuyến nghị tổng hợp (fallback theo mục 4.5 nếu API không trả về).
  String get generalRecommendationContent {
    if (message.isNotEmpty) return message;
    final score = healthScore;
    if (score == null) return 'Thiếu dữ liệu tính toán';
    final scoreText = score.toStringAsFixed(0);
    if (score >= 80) {
      return 'Điểm sức khỏe tài chính của bạn đạt $scoreText/100, ở mức rất tốt (rủi ro thấp). Các chỉ số về nợ, tiết kiệm, dòng tiền và quỹ dự phòng đang được kiểm soát hiệu quả.';
    }
    if (score >= 66) {
      return 'Điểm sức khỏe tài chính của bạn đạt $scoreText/100, ở mức ổn định (rủi ro thấp). Nhìn chung tình hình tài chính đang đi đúng hướng, tuy nhiên bạn vẫn có thể rà soát thêm các chỉ số thành phần để tối ưu tỷ lệ tiết kiệm và quỹ dự phòng.';
    }
    if (score >= 50) {
      return 'Điểm sức khỏe tài chính của bạn đạt $scoreText/100, ở mức trung bình (rủi ro trung bình). Hãy ưu tiên cân đối chi tiêu, duy trì dòng tiền dương và từng bước gia tăng quỹ dự phòng.';
    }
    if (score >= 33) {
      return 'Điểm sức khỏe tài chính của bạn đạt $scoreText/100, ở mức dưới trung bình (rủi ro trung bình). Hãy rà soát lại các khoản chi không thiết yếu và lập kế hoạch cải thiện tỷ lệ tiết kiệm.';
    }
    return 'Điểm sức khỏe tài chính của bạn đạt $scoreText/100, đang ở mức cảnh báo (rủi ro cao). Hãy ưu tiên cắt giảm chi tiêu không thiết yếu, hạn chế phát sinh thêm nợ và tập trung ổn định dòng tiền hàng tháng.';
  }

  String get scoreStatusLabel => statusLabelForScore(healthScore);

  static String statusLabelForScore(double? score) {
    if (score == null) return 'Thiếu dữ liệu tính toán';
    if (score >= 80) return 'Rất tốt';
    if (score >= 66) return 'Ổn định';
    if (score >= 50) return 'Trung bình';
    if (score >= 33) return 'Cần chú ý';
    return 'Cảnh báo';
  }
}
