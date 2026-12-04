import '../../../core/network/api_client.dart';
import '../../../core/config/api_config.dart';
import '../models/finance.dart';

abstract class FinanceService {
  factory FinanceService({ApiClient? apiClient, required String token}) {
    return HttpFinanceService(apiClient: apiClient, token: token);
  }
  Future<Finance> getFinance();
}

class HttpFinanceService implements FinanceService {
  final ApiClient _apiclient;
  final String _token;
  HttpFinanceService({ApiClient? apiClient, required String token})
    : _apiclient = apiClient ?? ApiClient(),
      _token = token;
  @override
  Future<Finance> getFinance() async {
    final response = await _apiclient.get(
      ApiConfig.financeEndpoint,
      token: _token,
    );
    return Finance.fromJson(response['data']);
  }
}
