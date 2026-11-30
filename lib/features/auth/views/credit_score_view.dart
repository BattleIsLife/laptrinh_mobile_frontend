
import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../controllers/credit_score_controller.dart';
import '../models/credit_score_model.dart';
import 'credit_history_view.dart';
import 'credit_recommendation_view.dart';
class CreditScoreView extends StatefulWidget {
  final CreditScoreController? controller;

  const CreditScoreView({super.key, this.controller});

  @override
  State<CreditScoreView> createState() => _CreditScoreViewState();
}

class _CreditScoreViewState extends State<CreditScoreView> {
  // Bảng màu trung tính + màu nhấn, phù hợp giao diện tài chính/ngân hàng.
  static const Color _navy = Color(0xFF203653);
  static const Color _teal = Color(0xFF0F766E);
  static const Color _pageBackground = Color(0xFFF4F6F9);
  static const Color _cardBackground = Color(0xFFFFFFFF);
  static const Color _softSurface = Color(0xFFF7F9FC);
  static const Color _border = Color(0xFFE3E8EF);
  static const Color _mutedText = Color(0xFF778397);
  static const Color _green = Color(0xFF21865A);
  static const Color _amber = Color(0xFFD28A24);
  static const Color _red = Color(0xFFD34B4B);
  static const Color _purple = Color(0xFF7663B5);
  static const Color _blue = Color(0xFF4779B8);

  late final CreditScoreController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CreditScoreController();
    _controller.loadLatestScore();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  String _tierLabel(String rawTier) {
    switch (rawTier.toUpperCase()) {
      case 'VERY GOOD':
      case 'EXCELLENT':
      case 'GOOD':
        return 'Tốt';
      case 'FAIR':
        return 'Trung bình';
      case 'POOR':
        return 'Thấp';
      default:
        return rawTier.isEmpty ? 'Chưa xếp hạng' : rawTier;
    }
  }

  Color _tierColor(String rawTier) {
    switch (rawTier.toUpperCase()) {
      case 'VERY GOOD':
      case 'EXCELLENT':
      case 'GOOD':
        return _green;
      case 'FAIR':
        return _amber;
      case 'POOR':
        return _red;
      default:
        return _teal;
    }
  }

  IconData _factorIcon(String key) {
    switch (key) {
      case 'payment':
        return Icons.verified_user_outlined;
      case 'utilization':
        return Icons.warning_amber_rounded;
      case 'age':
        return Icons.schedule;
      case 'mix':
        return Icons.pie_chart_outline;
      case 'new':
        return Icons.credit_card;
      default:
        return Icons.analytics_outlined;
    }
  }

  Color _factorColor(String key) {
    switch (key) {
      case 'payment':
        return _green;
      case 'utilization':
        return _amber;
      case 'age':
        return _blue;
      case 'mix':
        return _purple;
      case 'new':
        return _teal;
      default:
        return _navy;
    }
  }

  String _formatFactorValue(ScoreFactorModel factor) {
    final val = factor.result;
    final cleanNum = val == val.roundToDouble()
        ? val.toInt().toString()
        : val.toStringAsFixed(2);

    switch (factor.key) {
      case 'payment':
      case 'utilization':
        return '$cleanNum%';
      case 'age':
        return '$cleanNum năm';
      case 'mix':
        return '$cleanNum loại';
      case 'new':
        return '$cleanNum yêu cầu';
      default:
        return cleanNum;
    }
  }

  double _factorProgress(ScoreFactorModel factor) {
    final val = factor.result;
    switch (factor.key) {
      case 'payment':
        return (val / 100.0).clamp(0.0, 1.0);
      case 'utilization':
        // Tỷ lệ sử dụng hạn mức càng thấp càng tốt (ngưỡng tham chiếu 100%)
        return (1.0 - (val / 100.0)).clamp(0.05, 1.0);
      case 'age':
        // Mốc tham chiếu 7 năm
        return (val / 7.0).clamp(0.0, 1.0);
      case 'mix':
        // Mốc tham chiếu 5 loại
        return (val / 5.0).clamp(0.0, 1.0);
      case 'new':
        // Ít mở mới trong 12 tháng thì thanh hiển thị tích cực cao hơn
        return (1.0 - (val / 5.0)).clamp(0.1, 1.0);
      default:
        return (val / 100.0).clamp(0.0, 1.0);
    }
  }

  Future<void> _handleRecalculate() async {
    final ok = await _controller.recalculateScore();
    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tính điểm tín dụng thành công'),
          backgroundColor: _green,
        ),
      );
    } else if (_controller.requiredData.isNotEmpty) {
      await _showRequiredDataDialog(_controller.requiredData);
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_controller.errorMessage!),
          backgroundColor: _red,
        ),
      );
    }
  }

  Future<void> _showRequiredDataDialog(Map<String, String> requiredData) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dữ liệu chưa đầy đủ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vui lòng bổ sung các thông tin sau để hệ thống chấm điểm:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            ...requiredData.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '• ${e.value}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  Future<void> _openRecommendationsSheet() async {
  final scoreId = _controller.currentScore?.id;

  if (scoreId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chưa có mã điểm tín dụng để lấy khuyến nghị'),
      ),
    );
    return;
  }

  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CreditRecommendationView(
        scoreId: scoreId,
        controller: _controller,
      ),
    ),
  );
}

  Future<void> _openHistorySheet() async {
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CreditHistoryView(
        latestScore: _controller.currentScore,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _cardBackground,
        foregroundColor: _navy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.account_balance, color: _navy),
          onPressed: () {},
        ),
        title: const Text('Đánh giá'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: _navy,
            ),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: _teal.withValues(alpha: 0.12),
              child: const Icon(
                Icons.person_outline,
                size: 18,
                color: _navy,
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final model = _controller.currentScore;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _teal.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.speed_outlined,
                              size: 18,
                              color: _navy,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Điểm tín dụng',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                              Text(
                                'Dựa trên mô hình tín dụng FICO Score',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 130,
                        child: CustomPaint(
                          painter: _ScoreArcPainter(
                            score: model?.score ?? 0,
                            activeColor: _tierColor(model?.scoreTier ?? ''),
                            trackColor: _border,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: '${model?.score ?? '--'}',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: '/850',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _tierColor(model?.scoreTier ?? '')
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _tierLabel(model?.scoreTier ?? ''),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _tierColor(model?.scoreTier ?? ''),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '300 (Thấp)',
                            style: TextStyle(
                              fontSize: 10,
                              color: _mutedText,
                            ),
                          ),
                          Text(
                            '850 (Tối đa)',
                            style: TextStyle(
                              fontSize: 10,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '5 Yếu tố cấu thành',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _navy,
                            ),
                          ),
                          Text(
                            model?.calculatedAt != null
                                ? 'Cập nhật mới nhất: ${model!.calculatedAt}'
                                : 'Chưa có đánh giá',
                            style: const TextStyle(
                              fontSize: 11,
                              color: _teal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (model == null || model.breakdown.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Nhấn "Đánh giá lại" để hệ thống tính điểm tín dụng cho bạn.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: _mutedText,
                            ),
                          ),
                        )
                      else
                        ...model.breakdown.map(
                          (factor) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _softSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          _factorIcon(factor.key),
                                          size: 16,
                                          color: _factorColor(factor.key),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          factor.label,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: _navy,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      _formatFactorValue(factor),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: _factorColor(factor.key),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: _factorProgress(factor),
                                    minHeight: 5,
                                    backgroundColor: _border,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _factorColor(factor.key),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      AppButton(
                        text: 'Đánh giá lại',
                        icon: Icons.refresh,
                        isLoading: _controller.isCalculating,
                        onPressed: _handleRecalculate,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _openRecommendationsSheet,
                              icon: const Icon(Icons.assignment_outlined,
                                  size: 16),
                              label: const Text(
                                'Xem khuyến nghị',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _openHistorySheet,
                              icon: const Icon(Icons.history, size: 16),
                              label: const Text(
                                'Lịch sử đánh giá',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _teal.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: _navy,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Lưu ý: Điểm tín dụng là điểm đánh giá nội bộ của ứng dụng, không phải điểm tín dụng chính thức của ngân hàng hoặc CIC.',
                          style: TextStyle(
                            fontSize: 11,
                            color: _mutedText,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ScoreArcPainter extends CustomPainter {
  final int score;
  final Color activeColor;
  final Color trackColor;

  _ScoreArcPainter({
    required this.score,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final radius =
        (size.width < size.height * 2 ? size.width : size.height * 2) / 2 -
            strokeWidth;
    final center = Offset(size.width / 2, size.height - 16);
    final rect = Rect.fromCircle(center: center, radius: radius);

    const startAngle = 3.141592653589793; // pi
    const sweepTotal = 3.141592653589793; // pi

    canvas.drawArc(
      rect,
      startAngle,
      sweepTotal,
      false,
      Paint()
        ..color = trackColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final normalized = ((score - 300) / (850 - 300)).clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      startAngle,
      sweepTotal * normalized,
      false,
      Paint()
        ..color = activeColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreArcPainter oldDelegate) {
    return oldDelegate.score != score ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
