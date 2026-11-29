import 'package:flutter/material.dart';

import '../models/debt.dart';
import '../services/debt_service.dart';
import '../../../core/network/api_client.dart';

class DebtController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  //tạo isloading cho detail debt
  bool _isLoadingDetail = false;
  bool get isLoadingDetail => _isLoadingDetail;

  String? _detailError;
  String? get detailError => _detailError;
  Debt? _debtDetail;
  Debt? get debtDetail => _debtDetail;

  //debt

  List<Debt> _debt = [];
  List<Debt> get debt => _debt;
  bool _isSaving = false; // đang lưu hồ sơ
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  final Map<String, String> _fieldErrors = {};
  Map<String, String> get fieldErrors => Map.unmodifiable(_fieldErrors);

  final DebtService _debtService;
  DebtController({DebtService? debtservice, String? token, bool? useMock})
    : _debtService =
          debtservice ?? DebtService(token: token ?? '', useMock: useMock);

  //lập danh sách các khoản nợ đang hoạt động
  List<Debt> get activeDebts {
    return _debt.where((item) => !item.isSettled).toList();
  }

  //tính tổng tiền nợ còn lại
  double get totalRemainingDebt =>
      activeDebts.fold(0.0, (sum, item) => sum + item.remainingAmount);

  //đếm xem có bao nhiêu khoản sợ còn hoạt động
  int get activeDebtCount => activeDebts.length;

  //tính tổng tiền mỗi tháng phải đóng
  double get totalMonthlyPayment =>
      activeDebts.fold(0.0, (sum, item) => sum + item.monthlyPayment);

  //tính thời gian khi nào đến hạn
  String get nextDueDateText {
    if (activeDebts.isEmpty) return 'Không có';
    final today = DateTime.now().day;
    int? nearestThisMonth;
    int earliestNextMonth = 31;
    for (final debt in activeDebts) {
      final day = debt.dueDayOfMonth;

      // 1. Tìm ngày nhỏ nhất nhưng vẫn >= hôm nay (trong tháng này)
      if (day >= today) {
        if (nearestThisMonth == null || day < nearestThisMonth) {
          nearestThisMonth = day;
        }
      }
      if (day < earliestNextMonth) {
        earliestNextMonth = day;
      }
    }
    final chosenDay = nearestThisMonth ?? earliestNextMonth;
    final dayText = chosenDay < 10 ? '0$chosenDay' : '$chosenDay';
    return '$dayText hàng tháng';
  }

  Future<void> loaddebt() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _debt = await _debtService.getDebt();
      // Cập nhật dữ liệu profile trong controller nếu cần
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      print('>>> DEBUG loaddebt error: $e'); // thêm dòng này
      print('>>> DEBUG error type: ${e.runtimeType}');
      _errorMessage = "Đã xảy ra lỗi không xác định. Vui lòng thử lại sau.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> adddebt(Debt debt) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _debtService.addDebt(debt);
      await loaddebt(); //vẽ lại giao diện
      return true;
    } on ApiException catch (e) {
      final data = e.responseData;
      final rawErrors = data is Map ? data['errors'] : null;
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) // rawerrors là một map kiểu key: value không thể lặp được phải dùng entries để biến (key,value)
        {
          if (entry.value is String) {
            _fieldErrors[entry.key.toString()] = entry.value as String;
          }
        }
      }
      _errorMessage = _fieldErrors.isEmpty ? e.message : null;
      return false;
    } catch (e) {
      _errorMessage = "Đã xảy ra lỗi không xác định. Vui lòng thử lại sau.";
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearFieldError(String fieldName) {
    if (_fieldErrors.containsKey(fieldName)) {
      _fieldErrors.remove(fieldName);
      notifyListeners(); // Báo cho giao diện vẽ lại để tắt chữ đỏ
    }
  }

  Future<void> loadDebtDetail(String id) async {
    _isLoadingDetail = true;
    _detailError = null;
    _debtDetail = null;
    notifyListeners();

    try {
      _debtDetail = await _debtService.getDebtById(id);
    } on ApiException catch (error) {
      _detailError = error.message;
    } catch (_) {
      _detailError = 'Không tải được chi tiết khoản nợ.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }
}
//controller truyền token xuống debtservice và thực hiện chạy gội get và patch
