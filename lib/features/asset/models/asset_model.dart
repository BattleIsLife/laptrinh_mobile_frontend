/// Model đại diện cho 1 Tài sản theo API /api/assets.
class AssetModel {
  final int id;
  final int userId;
  final String assetType; // REAL_ESTATE, VEHICLE, GOLD, STOCK, CASH, OTHER
  final String name;
  final double currentValue;
  final String createdAt;
  final String updatedAt;

  const AssetModel({
    required this.id,
    required this.userId,
    required this.assetType,
    required this.name,
    required this.currentValue,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Tạo đối tượng từ JSON trả về của API.
  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      assetType: json['asset_type']?.toString() ?? 'OTHER',
      name: json['name']?.toString() ?? '',
      currentValue: _toDouble(json['current_value']),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  String get assetTypeLabel {
    switch (assetType) {
      case 'REAL_ESTATE':
        return 'Bất động sản';
      case 'VEHICLE':
        return 'Xe cộ';
      case 'GOLD':
        return 'Vàng';
      case 'STOCK':
        return 'Chứng khoán';
      case 'CASH':
        return 'Tiền mặt';
      case 'OTHER':
      default:
        return 'Khác';
    }
  }
}
