import 'dart:async';

import '../../../core/network/api_client.dart';
import '../models/forgot_password_model.dart';
import '../models/user.dart';
import 'auth_service.dart';

class _MockUserRecord {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  String password;

  _MockUserRecord({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });
}

/// Mock Service dùng để test các màn hình Auth (Đăng nhập, Đăng ký, Quên mật khẩu)
/// offline mà không cần bật Backend Node.js / Docker.
class MockAuthService implements AuthService {
  final Duration delay;
  final String defaultOtp;

  MockAuthService({
    this.delay = const Duration(milliseconds: 300),
    this.defaultOtp = '123456',
  });

  final List<_MockUserRecord> _users = [
    _MockUserRecord(
      id: 1,
      fullName: 'Nguyen Van Test',
      email: 'test@gmail.com',
      phone: '0912345678',
      password: 'Abc123456',
    ),
  ];

  final Map<String, String> _otpByEmail = {};
  int _nextId = 2;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(delay);

    final normalizedEmail = email.trim().toLowerCase();
    final index = _users.indexWhere(
      (u) => u.email.toLowerCase() == normalizedEmail && u.password == password,
    );

    if (index == -1) {
      throw ApiException(
        'Email hoặc mật khẩu không chính xác',
        statusCode: 401,
      );
    }

    final record = _users[index];
    return AuthResult(
      user: User(id: record.id, email: record.email, name: record.fullName),
      token: 'mock_jwt_token_user_${record.id}',
    );
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(delay);

    final normalizedEmail = email.trim().toLowerCase();
    final exists = _users.any(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );

    if (exists) {
      throw ApiException('Email này đã được đăng ký', statusCode: 400);
    }

    _users.add(
      _MockUserRecord(
        id: _nextId++,
        fullName: fullName.trim(),
        email: normalizedEmail,
        phone: phone.trim(),
        password: password,
      ),
    );
  }

  @override
  Future<String> getOtp({required ForgotPasswordModel request}) async {
    await Future.delayed(delay);

    final normalizedEmail = request.email.trim().toLowerCase();
    final exists = _users.any(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );

    if (!exists) {
      throw ApiException(
        'Email này chưa được liên kết với tài khoản nào',
        statusCode: 400,
      );
    }

    _otpByEmail[normalizedEmail] = defaultOtp;
    return 'Đã sinh ra mã OTP (Mock OTP: $defaultOtp)';
  }

  @override
  Future<void> verifyOtp({required String email, required String otp}) async {
    await Future.delayed(delay);

    final cleanOtp = otp.trim();
    if (!RegExp(r'^[0-9]{6}$').hasMatch(cleanOtp)) {
      throw ApiException('Mã OTP phải gồm đúng 6 chữ số', statusCode: 400);
    }

    final normalizedEmail = email.trim().toLowerCase();
    final expectedOtp = _otpByEmail[normalizedEmail];
    if (expectedOtp == null || expectedOtp != cleanOtp) {
      throw ApiException('Mã OTP không đúng hoặc đã hết hạn', statusCode: 400);
    }
  }

  @override
  Future<String> resetPassword({required ForgotPasswordModel request}) async {
    await Future.delayed(delay);

    final normalizedEmail = request.email.trim().toLowerCase();
    final expectedOtp = _otpByEmail[normalizedEmail];
    if (expectedOtp == null || expectedOtp != request.otp.trim()) {
      throw ApiException('Mã OTP không đúng hoặc đã hết hạn', statusCode: 400);
    }

    if (request.password != request.confirmPassword) {
      throw ApiException('Mật khẩu xác nhận không khớp', statusCode: 400);
    }

    final index = _users.indexWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (index == -1) {
      throw ApiException('Không tìm thấy người dùng', statusCode: 404);
    }

    _users[index].password = request.password;
    _otpByEmail.remove(normalizedEmail);

    return 'Đã đổi mật khẩu thành công!!';
  }
}
