class DashboardData {
  final DashboardUserInfo userInfo;
  final FinancialHealthSummary financialHealth;
  final MonthlyFinanceSummary monthlyFinance;
  final CreditScoreSummary creditScore;
  final List<DashboardAlert> alerts;

  const DashboardData({
    required this.userInfo,
    required this.financialHealth,
    required this.monthlyFinance,
    required this.creditScore,
    required this.alerts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final rawAlerts = json['alerts'];
    return DashboardData(
      userInfo: DashboardUserInfo.fromJson(
        (json['user_info'] as Map<String, dynamic>?) ?? const {},
      ),
      financialHealth: FinancialHealthSummary.fromJson(
        (json['financial_health'] as Map<String, dynamic>?) ?? const {},
      ),
      monthlyFinance: MonthlyFinanceSummary.fromJson(
        (json['monthly_finance'] as Map<String, dynamic>?) ?? const {},
      ),
      creditScore: CreditScoreSummary.fromJson(
        (json['credit_score'] as Map<String, dynamic>?) ?? const {},
      ),
      alerts: rawAlerts is List
          ? rawAlerts
                .whereType<Map<String, dynamic>>()
                .map(DashboardAlert.fromJson)
                .toList()
          : const [],
    );
  }
}

class DashboardUserInfo {
  final String fullName;
  final int unreadNotifications;

  const DashboardUserInfo({
    required this.fullName,
    required this.unreadNotifications,
  });

  factory DashboardUserInfo.fromJson(Map<String, dynamic> json) {
    return DashboardUserInfo(
      fullName: json['full_name']?.toString() ?? '',
      unreadNotifications:
          int.tryParse(json['unread_notifications']?.toString() ?? '') ?? 0,
    );
  }
}

class FinancialHealthSummary {
  final int score;
  final int maxScore;
  final String statusText; //trạng thái lấy từ risk_level
  final String rating; //low là tôt, medium là trung bình
  final String changeText; //số điểm score
  final List<ScoreHistoryPoint> history; // điểm

  const FinancialHealthSummary({
    required this.score,
    required this.maxScore,
    required this.statusText,
    required this.rating,
    required this.changeText,
    required this.history,
  });

  factory FinancialHealthSummary.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    return FinancialHealthSummary(
      score: int.tryParse(json['score']?.toString() ?? '') ?? 0,
      maxScore: int.tryParse(json['max_score']?.toString() ?? '') ?? 100,
      statusText: json['status_text']?.toString() ?? 'Chưa có dữ liệu',
      rating: json['rating']?.toString() ?? '--',
      changeText: json['change_text']?.toString() ?? '--',
      history: rawHistory is List
          ? rawHistory
                .whereType<Map<String, dynamic>>()
                .map(ScoreHistoryPoint.fromJson)
                .toList()
          : const [],
    );
  }
}

class ScoreHistoryPoint {
  final String month;
  final double score;

  const ScoreHistoryPoint({required this.month, required this.score});

  factory ScoreHistoryPoint.fromJson(Map<String, dynamic> json) {
    return ScoreHistoryPoint(
      month: json['month']?.toString() ?? '',
      score: double.tryParse(json['score']?.toString() ?? '') ?? 0.0,
    );
  }
}

class MonthlyFinanceSummary {
  final String monthYear;
  final double totalIncome;
  final double totalExpense;
  final double netCashflow;
  final double savingsRate;

  const MonthlyFinanceSummary({
    required this.monthYear,
    required this.totalIncome, //tổng thu nhập
    required this.totalExpense,
    required this.netCashflow, //tài khoản ròng
    required this.savingsRate, //tài khoản tiết kiệm
  });

  factory MonthlyFinanceSummary.fromJson(Map<String, dynamic> json) {
    return MonthlyFinanceSummary(
      monthYear: json['month_year']?.toString() ?? '',
      totalIncome:
          double.tryParse(json['total_income']?.toString() ?? '') ?? 0.0,
      totalExpense:
          double.tryParse(json['total_expense']?.toString() ?? '') ?? 0.0,
      netCashflow:
          double.tryParse(json['net_cashflow']?.toString() ?? '') ?? 0.0,
      savingsRate:
          double.tryParse(json['savings_rate']?.toString() ?? '') ?? 0.0,
    );
  }
}

class CreditScoreSummary {
  final int score;
  final int maxScore;
  final String tierText;
  final String riskText;
  final CommunityRank communityRank;

  const CreditScoreSummary({
    required this.score, //số điểm
    required this.maxScore, //số điểm max
    required this.tierText,
    required this.riskText, //rủi ro thấp
    required this.communityRank,
  });

  factory CreditScoreSummary.fromJson(Map<String, dynamic> json) {
    return CreditScoreSummary(
      score: int.tryParse(json['score']?.toString() ?? '') ?? 0,
      maxScore: int.tryParse(json['max_score']?.toString() ?? '') ?? 850,
      tierText: json['tier_text']?.toString() ?? 'Chưa đánh giá',
      riskText: json['risk_text']?.toString() ?? '',
      communityRank: CommunityRank.fromJson(
        (json['community_rank'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class CommunityRank {
  final int topPercentage;
  final int higherThanPercentage;

  const CommunityRank({
    required this.topPercentage,
    required this.higherThanPercentage,
  });

  factory CommunityRank.fromJson(Map<String, dynamic> json) {
    return CommunityRank(
      topPercentage:
          int.tryParse(json['top_percentage']?.toString() ?? '') ?? 0,
      higherThanPercentage:
          int.tryParse(json['higher_than_percentage']?.toString() ?? '') ?? 0,
    );
  }
}

class DashboardAlert {
  final String id;
  final String type;
  final String title;
  final String tag;
  final String tagColor;
  final String content;

  const DashboardAlert({
    required this.id,
    required this.type,
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.content,
  });

  factory DashboardAlert.fromJson(Map<String, dynamic> json) {
    return DashboardAlert(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      tag: json['tag']?.toString() ?? 'Cảnh báo',
      tagColor: json['tag_color']?.toString() ?? 'warning',
      content: json['content']?.toString() ?? '',
    );
  }
}
