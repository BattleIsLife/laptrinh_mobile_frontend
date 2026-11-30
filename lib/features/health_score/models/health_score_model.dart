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

/// Khuyến nghị tài chính được sinh theo mã rule trong tài liệu API.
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

  /// Đánh giá chỉ số DTI theo mục 3 & 4.1 trong tài liệu API.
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

  /// Đánh giá chỉ số Saving Rate theo mục 3 & 4.2 trong tài liệu API.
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

  /// Đánh giá chỉ số Cashflow 3 tháng gần nhất theo mục 3 & 4.3 trong tài liệu API.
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

  /// Đánh giá Quỹ dự phòng khẩn cấp theo mục 3 & 4.4 trong tài liệu API.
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

  /// Sinh danh sách khuyến nghị theo quy tắc API, sắp xếp theo mức độ ưu tiên.
  List<HealthRecommendation> generateRecommendations() {
    final list = [
      evaluateDti(),
      evaluateSavingRate(),
      evaluateCashflow(),
      evaluateEmergencyFund(),
    ];
    list.sort((a, b) => a.priority.sortOrder.compareTo(b.priority.sortOrder));
    return list;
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
