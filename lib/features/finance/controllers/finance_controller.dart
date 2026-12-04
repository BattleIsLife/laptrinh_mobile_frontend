import 'package:flutter/material.dart';

import '../models/finance.dart';
import '../services/finance_service.dart';
import '../../../core/network/api_client.dart';

class FinanceController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Finance? _finance;
  Finance? get finance => _finance;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final FinanceService _financeservice;
  FinanceController({
    FinanceService? financeservice,
    String? token,
    bool? useMock,
  }) : _financeservice = financeservice ?? FinanceService(token: token ?? '');

  Future<void> loadfinance() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _finance = await _financeservice.getFinance();
      notifyListeners();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = "Đã xảy ra lỗi không xác định. Vui lòng thử lại sau.";
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
