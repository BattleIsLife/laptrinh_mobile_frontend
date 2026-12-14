Map<String, dynamic> _asJsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

double _jsonDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

class FinancialHealthProfile {
  final double score;
  final double maxScore;
  final String statusText;

  const FinancialHealthProfile({
    this.score = 0,
    this.maxScore = 100,
    this.statusText = 'Chưa có dữ liệu',
  });

  factory FinancialHealthProfile.fromJson(dynamic value) {
    final json = _asJsonMap(value);
    return FinancialHealthProfile(
      score: _jsonDouble(json['score']),
      maxScore: _jsonDouble(json['max_score'], fallback: 100),
      statusText: json['status_text']?.toString() ?? 'Chưa có dữ liệu',
    );
  }
}

class CreditScoreProfile {
  final double score;
  final double maxScore;
  final String tierText;

  const CreditScoreProfile({
    this.score = 0,
    this.maxScore = 850,
    this.tierText = 'Chưa có dữ liệu',
  });

  factory CreditScoreProfile.fromJson(dynamic value) {
    final json = _asJsonMap(value);
    return CreditScoreProfile(
      score: _jsonDouble(json['score']),
      maxScore: _jsonDouble(json['max_score'], fallback: 850),
      tierText: json['tier_text']?.toString() ?? 'Chưa có dữ liệu',
    );
  }
}

class Profile {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String? occupation;
  final DateTime? date_of_birth;
  final int numberofdependents;
  final double monthlyincome;
  final FinancialHealthProfile financialHealth;
  final CreditScoreProfile creditScore;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Profile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.occupation,
    this.date_of_birth,
    required this.numberofdependents,
    required this.monthlyincome,
    this.financialHealth = const FinancialHealthProfile(),
    this.creditScore = const CreditScoreProfile(),
    this.createdAt,
    this.updatedAt,
  });
  //chuyển một object nhận từ backend trả về thành một object Profile
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      occupation: json['occupation'] ?? '',
      date_of_birth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth']).toLocal()
          : null,
      numberofdependents: json['number_of_dependents'] ?? 0,
      monthlyincome:
          double.tryParse(json['monthly_income']?.toString() ?? '') ?? 0.0,
      financialHealth: FinancialHealthProfile.fromJson(
        json['financial_health'],
      ),
      creditScore: CreditScoreProfile.fromJson(json['credit_score']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
          ?.toLocal(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '')
          ?.toLocal(),
    );
  }
  //biến hồ sơ thành một json để gửi lên backend phục vụ việc update thông tin hồ sơ
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'occupation': occupation,
      if (date_of_birth != null)
        'date_of_birth':
            '${date_of_birth!.year.toString().padLeft(4, '0')}-'
            '${date_of_birth!.month.toString().padLeft(2, '0')}-'
            '${date_of_birth!.day.toString().padLeft(2, '0')}',
      'number_of_dependents': numberofdependents,
      'monthly_income': monthlyincome,
    };
  }

  Map<String, dynamic> toUpdate() {
    return {
      'full_name': fullName,
      'occupation': occupation,
      if (date_of_birth != null)
        'date_of_birth':
            '${date_of_birth!.year.toString().padLeft(4, '0')}-'
            '${date_of_birth!.month.toString().padLeft(2, '0')}-'
            '${date_of_birth!.day.toString().padLeft(2, '0')}',
      'number_of_dependents': numberofdependents,
      'monthly_income': monthlyincome.toStringAsFixed(2),
    };
  }
}
