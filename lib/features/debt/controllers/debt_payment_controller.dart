import 'package:flutter/material.dart';

import '../models/debt.dart';
import '../models/payment.dart';
import '../services/debt_service.dart';
import '../../../core/network/api_client.dart';

class DebtPaymentController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isLoadingUnpaid = false;
  bool get isLoadingUnpaid => _isLoadingUnpaid;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  List<Debt>? _debt;
  List<Debt>? get debt => _debt;
  List<DebtPayment> _payment = [];
  List<DebtPayment> get payment => _payment;
  List<DebtPayment> _unPayment = [];
  List<DebtPayment> get unPayment => _unPayment;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final DebtService _debtservice;
  DebtPaymentController({
    DebtService? debtservice,
    String? token,
    bool? useMock,
  }) : _debtservice =
           debtservice ?? DebtService(token: token ?? '', useMock: useMock);

  Future<void> loadpayment() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payment = await _debtservice.getPayment();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Không tải được danh sách kỳ thanh toán.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUnpayment() async {
    _isLoadingUnpaid = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _unPayment = await _debtservice.getUnPayment();
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Không tải được danh sách kỳ chưa thanh toán.';
    } finally {
      _isLoadingUnpaid = false;
      notifyListeners();
    }
  }

  Future<bool> recordPayment({
    required String paymentId,
    required double amount,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _debtservice.recordPayment(
        paymentId: paymentId,
        amountPaid: amount,
      );
      await Future.wait([
        loadpayment(),
        loadUnpayment(),
      ]); // Load lại cả 2 danh sách
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      print('>>> DEBUG loadUnpayment error: $e');
      _errorMessage = 'Không tải được danh sách kỳ chưa thanh toán.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
