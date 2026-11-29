import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../services/profile_service.dart';
import '../../../core/network/api_client.dart';

class ProfileController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Profile? _profile;
  Profile? get profile => _profile;
  bool _isSaving = false; // đang lưu hồ sơ
  bool get isSaving => _isSaving;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  final Map<String, String> _fieldErrors = {};
  Map<String, String> get fieldErrors => Map.unmodifiable(_fieldErrors);

  final ProfileService _profileservice;
  ProfileController({
    ProfileService? profileservice,
    String? token,
    bool? useMock,
  }) : _profileservice =
           profileservice ?? ProfileService(token: token, useMock: useMock);

  Future<void> loadprofile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _profile = await _profileservice.getProfile();
      // Cập nhật dữ liệu profile trong controller nếu cần
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } on ApiException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = "Đã xảy ra lỗi không xác định. Vui lòng thử lại sau.";
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateprofile(Profile profile) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _profile = await _profileservice.updateProfile(profile);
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

  void clearFieldError(String field) {
    if (_fieldErrors.containsKey(field)) {
      _fieldErrors.remove(field);
      notifyListeners(); // báo UI rebuild → lỗi biến mất
    }
  }
}
