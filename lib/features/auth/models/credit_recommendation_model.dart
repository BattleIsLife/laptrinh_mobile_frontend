class CreditRecommendationModel {
  final String? current;
  final String? target;
  final String title;
  final String content;
  final String type; // PAYMENT, UTILIZATION, AGE, MIX, NEW
  final String priority; // HIGH, MEDIUM, LOW
  final bool isRead;

  const CreditRecommendationModel({
    this.current,
    this.target,
    required this.title,
    required this.content,
    required this.type,
    required this.priority,
    this.isRead = false,
  });

  factory CreditRecommendationModel.fromJson(Map<String, dynamic> json) {
    final rawRead = json['is_read'];
    final readBool = rawRead == true ||
        rawRead == 1 ||
        rawRead?.toString().trim() == '1' ||
        rawRead?.toString().toLowerCase() == 'true';

    return CreditRecommendationModel(
      current: json['current']?.toString().trim(),
      target: json['target']?.toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      content: (json['content'] ?? '').toString().trim(),
      type: (json['type'] ?? '').toString().trim().toUpperCase(),
      priority: (json['priority'] ?? 'LOW').toString().trim().toUpperCase(),
      isRead: readBool,
    );
  }
}