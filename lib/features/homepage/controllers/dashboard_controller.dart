import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

class DashboardController extends ChangeNotifier {
  final DashboardService _dashboardService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  DashboardData? _data;
  DashboardData? get data => _data;

  DashboardController({
    DashboardService? dashboardService,
    String? token,
    bool? useMock,
  }) : _dashboardService =
           dashboardService ??
           DashboardService(token: token ?? '', useMock: useMock);

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _dashboardService.getDashboard();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Không tải được dữ liệu tổng quan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
