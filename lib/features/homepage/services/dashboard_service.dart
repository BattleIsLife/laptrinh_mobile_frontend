import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';

abstract class DashboardService {
  factory DashboardService({
    ApiClient? apiClient,
    bool? useMock,
    required String token,
  }) {
    final shouldUseMock = useMock ?? ApiConfig.useMockService;
    if (shouldUseMock) {
      return MockDashboardService();
    }
    return HttpDashboardService(apiClient: apiClient, token: token);
  }

  Future<DashboardData> getDashboard();
}

class MockDashboardService implements DashboardService {
  @override
  Future<DashboardData> getDashboard() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const DashboardData(
      userInfo: DashboardUserInfo(fullName: '山田だリョウ', unreadNotifications: 3),
      financialHealth: FinancialHealthSummary(
        score: 82,
        maxScore: 100,
        statusText: 'Rất tích cực',
        rating: 'Tốt',
        changeText: '+4 điểm',
        history: [
          ScoreHistoryPoint(month: 'T5', score: 75),
          ScoreHistoryPoint(month: 'T6', score: 76),
          ScoreHistoryPoint(month: 'T7', score: 78),
          ScoreHistoryPoint(month: 'T8', score: 78),
          ScoreHistoryPoint(month: 'T9', score: 82),
        ],
      ),
      monthlyFinance: MonthlyFinanceSummary(
        monthYear: '09/2024',
        totalIncome: 25000000,
        totalExpense: 17000000,
        netCashflow: 8000000,
        savingsRate: 32,
      ),
      creditScore: CreditScoreSummary(
        score: 720,
        maxScore: 850,
        tierText: 'Mức Tốt',
        riskText: 'Rủi ro thấp',
        communityRank: CommunityRank(
          topPercentage: 36,
          higherThanPercentage: 64,
        ),
      ),
      alerts: [
        DashboardAlert(
          id: '1',
          type: 'UTILIZATION',
          title: 'Tỷ lệ sử dụng tín dụng cao',
          tag: 'Cảnh báo',
          tagColor: 'warning',
          content: 'Đang dùng 68% tổng hạn mức, nên duy trì dưới mức 30% để tối ưu điểm số tín nhiệm.',
        ),
        DashboardAlert(
          id: '2',
          type: 'EMERGENCY',
          title: 'Quỹ khẩn cấp chưa đủ',
          tag: 'Ưu tiên',
          tagColor: 'danger',
          content: 'Hiện tại chỉ đạt 1.8 tháng chi tiêu thực tế. Khuyến nghị dự phòng từ 3-6 tháng an toàn.',
        ),
      ],
    );
  }
}

class HttpDashboardService implements DashboardService {
  final ApiClient _apiClient;
  final String _token;

  HttpDashboardService({ApiClient? apiClient, required String token})
    : _apiClient = apiClient ?? ApiClient(),
      _token = token;

  @override
  Future<DashboardData> getDashboard() async {
    final response = await _apiClient.get(
      ApiConfig.dashboardEndpoint,
      token: _token,
    );
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Dữ liệu dashboard không hợp lệ.');
    }
    return DashboardData.fromJson(data);
  }
}
