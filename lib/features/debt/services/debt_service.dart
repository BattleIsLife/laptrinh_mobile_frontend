import '../models/debt.dart';
import '../models/payment.dart';
import '../../../core/network/api_client.dart';
import '../../../core/config/api_config.dart';

/// Các thao tác dữ liệu mà phần debt cần có.
abstract class DebtService {
  factory DebtService({
    ApiClient? apiClient,
    bool? useMock,
    required String token,
  }) {
    final shouldUseMock = useMock ?? ApiConfig.useMockService;
    if (shouldUseMock) {
      return MockDebtService();
    }
    return HttpProfileService(apiClient: apiClient, token: token);
  }
  Future<List<Debt>> getDebt();
  Future<List<DebtPayment>> getPayment();
  Future<Debt> getDebtById(String id);
  Future<List<DebtPayment>> getUnPayment();

  Future<Debt> addDebt(Debt debt);
  Future<void> recordPayment({
    required String paymentId,
    required double amountPaid,
  });
}

/// Dữ liệu giả để làm giao diện trước khi backend có API hồ sơ.
class MockDebtService implements DebtService {
  final List<Debt> _debt = [
    Debt(
      id: 'HC-88294',
      userId: 'user_1',
      lenderName: 'Home Credit',
      debtType: 'installment', // Khoản vay trả góp
      totalAmount: 100000000,
      remainingAmount: 75000000,
      creditLimit: 100000000,
      monthlyPayment: 3500000,
      interestRate: 12.5,
      startDate: DateTime(2024, 1, 15),
      endDate: DateTime(2027, 1, 15),
      dueDayOfMonth: 2,
      status: 'active',
      createdAt: DateTime(2024, 1, 15),
      updatedAt: DateTime.now(),
    ),
  ];
  final List<DebtPayment> _debtpayments = [
    DebtPayment(
      id: 'pay_1',
      debtId: 'HC-88294',
      dueDate: DateTime(2026, 9, 2),
      paymentDate: DateTime(2026, 9, 2),
      amountDue: 3500000,
      amountPaid: 3500000,
      isLate: false,
      dayLate: 0,
      status: 'late',
      createdAt: DateTime(2026, 9, 2),
    ),
  ];

  @override
  Future<List<Debt>> getDebt() async => _debt;

  @override
  Future<List<DebtPayment>> getPayment() async => _debtpayments;

  @override
  Future<Debt> addDebt(Debt debt) async {
    _debt.add(debt);
    return debt;
  }

  Future<List<DebtPayment>> getUnPayment() async => _debtpayments;

  @override
  Future<Debt> getDebtById(String id) async {
    return _debt.firstWhere((debt) => debt.id == id);
  }

  @override
  Future<void> recordPayment({
    required String paymentId,
    required double amountPaid,
  }) async {
    final index = _debtpayments.indexWhere(
      (payment) => payment.id == paymentId,
    );
    if (index == -1) {
      throw ApiException('Không tìm thấy kỳ thanh toán.');
    }
    final oldPayment = _debtpayments[index];
    final newAmountPaid = oldPayment.amountPaid + amountPaid;
    final updatePayment = DebtPayment(
      id: oldPayment.id,
      debtId: oldPayment.debtId,
      dueDate: oldPayment.dueDate,
      paymentDate: DateTime.now(),
      amountDue: oldPayment.amountDue,
      amountPaid: newAmountPaid,
      isLate: oldPayment.isLate,
      dayLate: oldPayment.dayLate,
      status: newAmountPaid >= oldPayment.amountDue
          ? (oldPayment.isLate ? 'paid' : 'late')
          : (oldPayment.isLate ? 'pending' : 'missed'),
      createdAt: oldPayment.createdAt,
    );
    _debtpayments[index] = updatePayment;
  }
}

class HttpProfileService implements DebtService {
  final ApiClient _apiClient;
  final String _token;

  HttpProfileService({ApiClient? apiClient, required String token})
    : _apiClient = apiClient ?? ApiClient(),
      _token = token;
  @override
  Future<List<Debt>> getDebt() async {
    final response = await _apiClient.get(
      ApiConfig.debtEndpoint,
      token: _token,
    );
    final data = response['data'];
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>() // Lọc bỏ phần tử lỗi/null
        .map((item) => Debt.fromJson(item)) // Chuyển từng Map -> Debt
        .toList(); // Đóng gói kết quả thành List<Debt>
  }

  @override
  Future<List<DebtPayment>> getPayment() async {
    final response = await _apiClient.get(
      ApiConfig.debtPaymentEndpoint,
      token: _token,
    );
    final data = response['data'];
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>() // Lọc bỏ phần tử lỗi/null
        .map((item) => DebtPayment.fromJson(item)) // Chuyển từng Map -> Debt
        .toList();
  }

  @override
  Future<List<DebtPayment>> getUnPayment() async {
    final response = await _apiClient.get(
      ApiConfig.debtUnPaymentEndpoint,
      token: _token,
    );
    final data = response['data'];
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>() // Lọc bỏ phần tử lỗi/null
        .map((item) => DebtPayment.fromJson(item)) // Chuyển từng Map -> Debt
        .toList();
  }

  @override
  Future<Debt> addDebt(Debt debt) async {
    final response = await _apiClient.post(
      ApiConfig.debtEndpoint,
      body: debt.toAdd(),
      token: _token,
    );
    return Debt.fromJson(response['data']);
  }

  @override
  Future<Debt> getDebtById(String id) async {
    final response = await _apiClient.get(
      '${ApiConfig.debtEndpoint}/$id',
      token: _token,
    );

    return Debt.fromJson(response['data']);
  }

  @override
  Future<void> recordPayment({
    required String paymentId,
    required double amountPaid,
  }) async {
    await _apiClient.patch(
      '${ApiConfig.debtPaymentEndpoint}/$paymentId',
      body: {'amount_paid': amountPaid},
      token: _token,
    );
  }
}
