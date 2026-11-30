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

  Future<void> _handleReEvaluate() async {
    final ok = await _controller.reEvaluate();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Đã đánh giá lại điểm sức khỏe tài chính'
              : (_controller.errorMessage ?? 'Đánh giá lại thất bại'),
        ),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
  }

  (Color color, Color bgColor, IconData icon) _priorityStyle(
    HealthRecommendationPriority priority,
  ) {
    switch (priority) {
      case HealthRecommendationPriority.high:
        return (Colors.red.shade700, Colors.red.shade50, Icons.warning_amber);
      case HealthRecommendationPriority.medium:
        return (Colors.orange.shade800, Colors.orange.shade50, Icons.info_outline);
      case HealthRecommendationPriority.low:
        return (Colors.blue.shade700, Colors.blue.shade50, Icons.thumb_up_alt_outlined);
      case HealthRecommendationPriority.info:
        return (Colors.blueGrey.shade700, Colors.blueGrey.shade50, Icons.help_outline);
      case HealthRecommendationPriority.positive:
        return (Colors.green.shade700, Colors.green.shade50, Icons.check_circle_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sức khỏe tài chính'),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final busy = _controller.isLoading || _controller.isReEvaluating;
              return TextButton.icon(
                onPressed: busy ? null : _handleReEvaluate,
                icon: _controller.isReEvaluating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: const Text('Đánh giá lại'),
              );
            },
          ),
        ],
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
                        onChanged: (_controller.isLoading ||
                                _controller.isReEvaluating)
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
                        onChanged: (_controller.isLoading ||
                                _controller.isReEvaluating)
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
                                      child: Column(
                                        children: [
                                          Text(
                                            _controller.errorMessage!,
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 12),
                                          ElevatedButton.icon(
                                            onPressed: _controller.isReEvaluating
                                                ? null
                                                : _handleReEvaluate,
                                            icon: const Icon(Icons.refresh),
                                            label: const Text('Thử đánh giá lại'),
                                          ),
                                        ],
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

    final dtiEval = model.evaluateDti();
    final savingEval = model.evaluateSavingRate();
    final emergencyEval = model.evaluateEmergencyFund();
    final cashflowEval = model.evaluateCashflow();
    final recommendations = _controller.recommendations.isNotEmpty
        ? _controller.recommendations
        : model.generateRecommendations();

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
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed:
                      _controller.isReEvaluating ? null : _handleReEvaluate,
                  icon: _controller.isReEvaluating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18),
                  label: Text(
                    _controller.isReEvaluating
                        ? 'Đang đánh giá...'
                        : 'Đánh giá lại',
                  ),
                ),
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
          evaluation: dtiEval,
        ),

        // 2. Chỉ số Tỷ lệ tiết kiệm (Saving Rate)
        _buildMetricCard(
          icon: Icons.savings,
          color: Colors.teal,
          title: 'Tỷ lệ tiết kiệm (Saving Rate)',
          valueText: model.savingRate.result != null
              ? '${model.savingRate.result!.toStringAsFixed(1)}%'
              : 'N/A (Thiếu dữ liệu)',
          evaluation: savingEval,
        ),

        // 3. Quỹ dự phòng khẩn cấp
        _buildMetricCard(
          icon: Icons.shield,
          color: Colors.orange,
          title: 'Quỹ dự phòng khẩn cấp',
          valueText: model.emergencyFundMonths.result != null
              ? '${model.emergencyFundMonths.result!.toStringAsFixed(1)} tháng'
              : 'N/A (Thiếu dữ liệu)',
          evaluation: emergencyEval,
        ),

        // 4. Dòng tiền 3 tháng gần nhất
        _buildMetricCard(
          icon: Icons.show_chart,
          color: Colors.blue,
          title: 'Dòng tiền 3 tháng gần nhất',
          valueText: _formatCashflowList(model.cashflowRecent.result),
          evaluation: cashflowEval,
        ),

        if (_controller.showRecommendations && recommendations.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'KHUYẾN NGHỊ TÀI CHÍNH',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '${recommendations.length} mục',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...recommendations.map(_buildRecommendationCard),
        ],
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color color,
    required String title,
    required String valueText,
    required HealthRecommendation evaluation,
  }) {
    final scoreBadge = evaluation.score != null
        ? '${evaluation.score}/100'
        : 'N/A';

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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Điểm: $scoreBadge',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color,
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
            if (evaluation.message.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                evaluation.message,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(HealthRecommendation item) {
    final (accent, bgColor, icon) = _priorityStyle(item.priority);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: bgColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accent.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.category,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '${item.ruleCode} • ${item.priority.label}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.message,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
