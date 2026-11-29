import 'package:flutter/material.dart';

import '../controllers/health_score_controller.dart';
import '../models/health_score_model.dart';

/// Màn hình hiển thị Điểm sức khỏe tài chính và các khuyến nghị.
class HealthScoreView extends StatefulWidget {
  final String? token;
  final HealthScoreController? controller;

  const HealthScoreView({super.key, this.token, this.controller});

  @override
  State<HealthScoreView> createState() => _HealthScoreViewState();
}

class _HealthScoreViewState extends State<HealthScoreView> {
  late final HealthScoreController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = HealthScoreController(token: widget.token);
      _ownsController = true;
    }

    _controller.fetchHealthScore();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Color _getScoreColor(double? score) {
    if (score == null) return Colors.grey;
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String _formatCashflowList(List<double?> values) {
    if (values.isEmpty) return 'Chưa có dữ liệu';
    final labels = values.map((v) {
      if (v == null) return 'N/A';
      return '${v.toStringAsFixed(0)} đ';
    }).toList();
    return labels.join('  |  ');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sức khỏe tài chính'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return Column(
            children: [
              // Thanh chọn Tháng / Năm để tính điểm
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _controller.selectedMonth,
                        decoration: const InputDecoration(
                          labelText: 'Tháng',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: List.generate(12, (i) => i + 1)
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text('Tháng $m'),
                              ),
                            )
                            .toList(),
                        onChanged: _controller.isLoading
                            ? null
                            : (val) {
                                if (val != null) {
                                  _controller.changeMonthYear(
                                    val,
                                    _controller.selectedYear,
                                  );
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _controller.selectedYear,
                        decoration: const InputDecoration(
                          labelText: 'Năm',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: List.generate(6, (i) => now.year - 2 + i)
                            .map(
                              (y) => DropdownMenuItem(
                                value: y,
                                child: Text('Năm $y'),
                              ),
                            )
                            .toList(),
                        onChanged: _controller.isLoading
                            ? null
                            : (val) {
                                if (val != null) {
                                  _controller.changeMonthYear(
                                    _controller.selectedMonth,
                                    val,
                                  );
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),

              // Nội dung kết quả
              Expanded(
                child: _controller.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _controller.fetchHealthScore,
                        child: _controller.errorMessage != null
                            ? ListView(
                                children: [
                                  const SizedBox(height: 100),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        _controller.errorMessage!,
                                        style: const TextStyle(color: Colors.red),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : _buildContent(_controller.data),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(HealthScoreModel? model) {
    if (model == null) {
      return ListView(
        children: const [
          SizedBox(height: 100),
          Center(child: Text('Chưa có dữ liệu điểm sức khỏe tài chính')),
        ],
      );
    }

    final scoreColor = _getScoreColor(model.healthScore);
    final scoreText = model.healthScore != null
        ? '${model.healthScore!.toStringAsFixed(0)} / 100'
        : 'N/A';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Card Điểm tổng hợp
        Card(
          color: scoreColor.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: scoreColor.withValues(alpha: 0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  'ĐIỂM SỨC KHỎE TÀI CHÍNH',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  scoreText,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  model.scoreStatusLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scoreColor,
                  ),
                ),
                if (model.healthScore == null && model.message.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    model.message,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 1. Chỉ số DTI
        _buildMetricCard(
          icon: Icons.credit_score,
          color: Colors.indigo,
          title: 'Tỷ lệ trả nợ / Thu nhập (DTI)',
          valueText: model.dti.result != null
              ? '${model.dti.result!.toStringAsFixed(1)}%'
              : 'N/A (Thiếu dữ liệu)',
          message: model.dti.message,
        ),

        // 2. Chỉ số Tỷ lệ tiết kiệm (Saving Rate)
        _buildMetricCard(
          icon: Icons.savings,
          color: Colors.teal,
          title: 'Tỷ lệ tiết kiệm (Saving Rate)',
          valueText: model.savingRate.result != null
              ? '${model.savingRate.result!.toStringAsFixed(1)}%'
              : 'N/A (Thiếu dữ liệu)',
          message: model.savingRate.message,
        ),

        // 3. Quỹ dự phòng khẩn cấp
        _buildMetricCard(
          icon: Icons.shield,
          color: Colors.orange,
          title: 'Quỹ dự phòng khẩn cấp',
          valueText: model.emergencyFundMonths.result != null
              ? '${model.emergencyFundMonths.result!.toStringAsFixed(1)} tháng'
              : 'N/A (Thiếu dữ liệu)',
          message: model.emergencyFundMonths.message,
        ),

        // 4. Dòng tiền 3 tháng gần nhất
        _buildMetricCard(
          icon: Icons.show_chart,
          color: Colors.blue,
          title: 'Dòng tiền 3 tháng gần nhất',
          valueText: _formatCashflowList(model.cashflowRecent.result),
          message: model.cashflowRecent.message,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color color,
    required String title,
    required String valueText,
    required String message,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Kết quả: $valueText',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                message,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
