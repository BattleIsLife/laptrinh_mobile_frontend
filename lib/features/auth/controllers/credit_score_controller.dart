import 'package:flutter/foundation.dart';

import '../models/credit_score_model.dart';
import '../services/credit_score_service.dart';

class CreditScoreController extends ChangeNotifier {
  final CreditScoreService _service;

  CreditScoreController({CreditScoreService? service})
      : _service = service ?? CreditScoreService();

  bool _isLoading = false;
  bool _isCalculating = false;
  bool _isLoadingHistory = false;
  bool _isLoadingRecommendations = false;

  String? _errorMessage;
  Map<String, String> _requiredData = {};

  CreditScoreModel? _currentScore;
  List<CreditScoreModel> _history = [];
  List<CreditRecommendationModel> _recommendations = [];

  bool get isLoading => _isLoading;
  bool get isCalculating => _isCalculating;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isLoadingRecommendations => _isLoadingRecommendations;

  String? get errorMessage => _errorMessage;
  Map<String, String> get requiredData => _requiredData;

  CreditScoreModel? get currentScore => _currentScore;
  List<CreditScoreModel> get history => _history;
  List<CreditRecommendationModel> get recommendations => _recommendations;

  /// Tải điểm tín dụng mới nhất khi mở màn hình.
  Future<void> loadLatestScore() async {
    _isLoading = true;
    _errorMessage = null;
    _requiredData = {};
    notifyListeners();

    try {
      _currentScore = await _service.getLatestCreditScore();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Gọi POST /api/credit_score/calculate để đánh giá lại và lưu kết quả mới.
  Future<bool> recalculateScore() async {
    _isCalculating = true;
    _errorMessage = null;
    _requiredData = {};
    notifyListeners();

    try {
      final calculated = await _service.calculateCreditScore();
      // Gọi lại GET /api/credit_score để đồng bộ id & calculated_at mới nhất từ CSDL.
      final latest = await _service.getLatestCreditScore();
      _currentScore = latest ?? calculated;
      return true;
    } on IncompleteCreditDataException catch (e) {
      _errorMessage = e.message;
      _requiredData = e.requiredData;
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isCalculating = false;
      notifyListeners();
    }
  }

  /// Lấy tối đa 5 lần tính điểm gần nhất.
  Future<void> loadHistory() async {
    _isLoadingHistory = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _service.getCreditScoreHistory();
      _history = list.length > 5 ? list.take(5).toList() : list;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// Lấy khuyến nghị theo mã điểm tín dụng (:id).
  Future<void> loadRecommendations(int scoreId) async {
    _isLoadingRecommendations = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recommendations = await _service.getRecommendations(scoreId);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingRecommendations = false;
      notifyListeners();
    }
  }
}