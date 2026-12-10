import 'package:flutter/material.dart';

import '../controllers/health_score_controller.dart';
import '../models/health_score_model.dart';

/// Màn hình hiển thị Điểm sức khỏe tài chính, Lịch sử đánh giá và các Khuyến nghị.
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
    if (score >= 66) return Colors.blue;
    if (score >= 50) return Colors.orange;
    if (score >= 33) return Colors.deepOrange;
    return Colors.red;
  }

  String _formatVnd(num amount) {
    final isNegative = amount < 0;
    final absRounded = amount.abs().toStringAsFixed(0);
    final formatted = absRounded.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    final signed =
        isNegative && absRounded != '0' ? '-$formatted' : formatted;
    return '$signed đ';
  }

  String _formatCashflowList(List<double?> values) {
    if (values.isEmpty) return 'Chưa có dữ liệu';
    final labels = values.map((v) {
      if (v == null) return 'N/A';
      return _formatVnd(v);
    }).toList();
    return labels.join('  |  ');
  }

  String _formatDateTime(DateTime? dt) {
    final local = dt?.toLocal();
    if (local == null) return 'Chưa có thời gian';
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year.toString();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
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

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.65,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Lịch sử đánh giá',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_controller.history.length} bản ghi',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (_controller.history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Chưa có lịch sử đánh giá nào.'),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _controller.history.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _controller.history[index];
                        final isSelected =
                            item.id == _controller.selectedHistoryId;
                        final color = _getScoreColor(item.score);
                        final scoreText = item.score != null
                            ? '${item.score!.toStringAsFixed(0)}/100'
                            : 'N/A';

                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: Colors.blue.withValues(alpha: 0.08),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            child: Text(
                              item.score != null
                                  ? item.score!.toStringAsFixed(0)
                                  : '-',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          title: Text(
                            item.formattedDate,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${item.scoreStatusLabel} • Điểm: $scoreText',
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.blue,
                                )
                              : const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.pop(ctx);
                            _controller.selectHistoryItem(item.id);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  (Color color, Color bgColor, IconData icon) _priorityStyle(
    HealthRecommendationPriority priority,
  ) {
    switch (priority) {
      case HealthRecommendationPriority.high:
        return (Colors.red.shade700, Colors.red.shade50, Icons.warning_amber);
      case HealthRecommendationPriority.medium:
        return (
          Colors.orange.shade800,
          Colors.orange.shade50,
          Icons.info_outline,
        );
      case HealthRecommendationPriority.low:
        return (
          Colors.blue.shade700,
          Colors.blue.shade50,
          Icons.thumb_up_alt_outlined,
        );
      case HealthRecommendationPriority.info:
        return (
          Colors.blueGrey.shade700,
          Colors.blueGrey.shade50,
          Icons.help_outline,
        );
      case HealthRecommendationPriority.positive:
        return (
          Colors.green.shade700,
          Colors.green.shade50,
          Icons.check_circle_outline,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sức khỏe tài chính'),
        actions: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final busy = _controller.isLoading || _controller.isReEvaluating;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Lịch sử đánh giá',
                    onPressed: busy ? null : _showHistorySheet,
                    icon: const Icon(Icons.history),
                  ),
                  TextButton.icon(
                    onPressed: busy ? null : _handleReEvaluate,
                    icon: _controller.isReEvaluating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: const Text('Đánh giá lại'),
                  ),
                ],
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
              // Thanh xem & chọn Lịch sử đánh giá (thay cho lọc theo Tháng/Năm)
              _buildHistoryBar(),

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
                                            onPressed:
                                                _controller.isReEvaluating
                                                    ? null
                                                    : _handleReEvaluate,
                                            icon: const Icon(Icons.refresh),
                                            label: const Text(
                                              'Thử đánh giá lại',
                                            ),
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

  Widget _buildHistoryBar() {
    final busy = _controller.isLoading || _controller.isReEvaluating;
    final selectedItem = _controller.selectedHistoryItem;
    final dateText = selectedItem != null
        ? selectedItem.formattedDate
        : (_controller.data?.calculatedAt != null
            ? _formatDateTime(_controller.data!.calculatedAt)
            : 'Chưa có bản ghi');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: InkWell(
        onTap: busy ? null : _showHistorySheet,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade50,
          ),
          child: Row(
            children: [
              const Icon(Icons.history, size: 20, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lịch sử đánh giá',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${_controller.history.length} bản ghi',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(HealthScoreModel? model) {
    if (model == null) {
      return ListView(
        children: [
          const SizedBox(height: 100),
          const Center(
            child: Text('Chưa có lịch sử điểm sức khỏe tài chính'),
          ),
          const SizedBox(height: 12),
          Center(
            child: ElevatedButton.icon(
              onPressed: _controller.isReEvaluating ? null : _handleReEvaluate,
              icon: const Icon(Icons.analytics_outlined),
              label: const Text('Đánh giá ngay'),
            ),
          ),
        ],
      );
    }

    final scoreColor = _getScoreColor(model.healthScore);
    final scoreText = model.healthScore != null
        ? '${model.healthScore!.toStringAsFixed(0)} / 100'
        : 'N/A';

    // Thứ tự ưu tiên các chỉ số thành phần:
    // 1. Quỹ dự phòng -> 2. DTI -> 3. Dòng tiền -> 4. Tỷ lệ tiết kiệm.
    final metricItems = <_MetricDisplayItem>[
      _MetricDisplayItem(
        icon: Icons.shield,
        color: Colors.orange,
        title: '1. Quỹ dự phòng khẩn cấp',
        valueText: model.emergencyFundMonths.result != null
            ? '${model.emergencyFundMonths.result!.toStringAsFixed(1)} tháng'
            : 'N/A (Thiếu dữ liệu)',
        evaluation: model.evaluateEmergencyFund(),
      ),
      _MetricDisplayItem(
        icon: Icons.credit_score,
        color: Colors.indigo,
        title: '2. Tỷ lệ trả nợ / Thu nhập (DTI)',
        valueText: model.dti.result != null
            ? '${model.dti.result!.toStringAsFixed(1)}%'
            : 'N/A (Thiếu dữ liệu)',
        evaluation: model.evaluateDti(),
      ),
      _MetricDisplayItem(
        icon: Icons.show_chart,
        color: Colors.blue,
        title: '3. Dòng tiền 3 tháng gần nhất',
        valueText: _formatCashflowList(model.cashflowRecent.result),
        evaluation: model.evaluateCashflow(),
      ),
      _MetricDisplayItem(
        icon: Icons.savings,
        color: Colors.teal,
        title: '4. Tỷ lệ tiết kiệm (Saving Rate)',
        valueText: model.savingRate.result != null
            ? '${model.savingRate.result!.toStringAsFixed(1)}%'
            : 'N/A (Thiếu dữ liệu)',
        evaluation: model.evaluateSavingRate(),
      ),
    ];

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

        // Khuyến nghị chung (Tổng hợp)
        const Text(
          'KHUYẾN NGHỊ CHUNG',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        _buildGeneralRecommendationCard(model),
        const SizedBox(height: 16),

        // 4 Thuộc tính / Chỉ số thành phần (sắp xếp theo độ ưu tiên)
        const Text(
          'CHỈ SỐ THÀNH PHẦN',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ...metricItems.map(_buildMetricCard),

        if (_controller.showRecommendations && recommendations.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'KHUYẾN NGHỊ TÀI CHÍNH RIÊNG',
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

  Widget _buildGeneralRecommendationCard(HealthScoreModel model) {
    final (accent, bgColor, icon) = _priorityStyle(model.generalPriority);
    return Card(
      margin: EdgeInsets.zero,
      color: bgColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accent.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    model.generalRecommendationTitle,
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
                    'Ưu tiên: ${model.generalPriority.label}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              model.generalRecommendationContent,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(_MetricDisplayItem item) {
    final evaluation = item.evaluation;
    final (priorityColor, _, _) = _priorityStyle(evaluation.priority);
    final scoreBadge =
        evaluation.score != null ? '${evaluation.score}/100' : 'N/A';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(item.icon, color: item.color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.title,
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
                    color: priorityColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    evaluation.priority.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: priorityColor,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Điểm: $scoreBadge',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: item.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Kết quả: ${item.valueText}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: item.color,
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

class _MetricDisplayItem {
  final IconData icon;
  final Color color;
  final String title;
  final String valueText;
  final HealthRecommendation evaluation;

  const _MetricDisplayItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.valueText,
    required this.evaluation,
  });
}
