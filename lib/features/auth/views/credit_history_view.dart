import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/credit_score_controller.dart';
import '../models/credit_score_model.dart';

class _Palette {
  static const navy = Color(0xFF203653);
  static const teal = Color(0xFF0F766E);
  static const green = Color(0xFF21865A);
  static const amber = Color(0xFFD28A24);
  static const red = Color(0xFFD34B4B);
  static const gray = Color(0xFF778397);

  static const background = Color(0xFFF4F6FA);
  static const cardBg = Colors.white;
  static const surfaceSoft = Color(0xFFF8FAFC);
  static const border = Color(0xFFE2E8F0);
  static const divider = Color(0xFFF1F5F9);

  static const tealSoft = Color(0xFFE6F4F1);
  static const greenSoft = Color(0xFFE7F6EE);
  static const amberSoft = Color(0xFFFCF3E6);
  static const redSoft = Color(0xFFFDECEC);
  static const graySoft = Color(0xFFF1F5F9);
}

class CreditHistoryView extends StatefulWidget {
  final CreditScoreController? controller;
  final CreditScoreModel? latestScore;

  const CreditHistoryView({
    super.key,
    this.controller,
    this.latestScore,
  });

  @override
  State<CreditHistoryView> createState() => _CreditHistoryViewState();
}

class _CreditHistoryViewState extends State<CreditHistoryView> {
  late final CreditScoreController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CreditScoreController();
    _controller.loadHistory();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  DateTime? _parseDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return null;
    final clean = rawDate.trim();
    final parsed = DateTime.tryParse(clean);
    if (parsed != null) return parsed.toLocal();

    final dateOnly = clean.split('T').first.split(' ').first;
    final parts = dateOnly.split('-');
    if (parts.length == 3) {
      if (parts[0].length == 4) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          return DateTime(y, m, d);
        }
      } else if (parts[2].length == 4) {
        final d = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final y = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          return DateTime(y, m, d);
        }
      }
    }
    return null;
  }

  String _formatDateLabel(String? rawDate, {bool withPrefix = true}) {
    if (rawDate == null || rawDate.trim().isEmpty) {
      return withPrefix ? 'Ngày --/--/----' : '--/--/----';
    }
    final dt = _parseDate(rawDate);
    if (dt != null) {
      final d = dt.day.toString().padLeft(2, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final y = dt.year.toString();
      return withPrefix ? 'Ngày $d/$m/$y' : '$d/$m/$y';
    }
    final clean = rawDate.trim().split('T').first.split(' ').first;
    return withPrefix ? 'Ngày $clean' : clean;
  }

  /// Sắp xếp tăng dần theo thời gian (cũ nhất trước -> mới nhất sau)
  /// mà không phụ thuộc vào chiều dữ liệu backend trả về.
  List<CreditScoreModel> _sortAscendingByTime(List<CreditScoreModel> items) {
    final indexed = items.asMap().entries.toList();
    indexed.sort((a, b) {
      final da = _parseDate(a.value.calculatedAt);
      final db = _parseDate(b.value.calculatedAt);
      if (da != null && db != null) {
        final cmp = da.compareTo(db);
        if (cmp != 0) return cmp;
      } else if (da != null) {
        return 1;
      } else if (db != null) {
        return -1;
      }
      return a.key.compareTo(b.key);
    });
    return indexed.map((e) => e.value).toList();
  }

  int? _parseChange(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final cleaned = raw.trim().replaceAll('+', '');
    return int.tryParse(cleaned);
  }

 String _formatChangeBadge(int? diff) {
  if (diff == null) return 'Chưa xác định';
  if (diff == 0) return '0 điểm';
  if (diff > 0) return '+$diff điểm';
  return '$diff điểm';
}

  Color _changeBgColor(int? diff) {
    if (diff == null || diff == 0) return _Palette.graySoft;
    if (diff > 0) return _Palette.greenSoft;
    return _Palette.redSoft;
  }

  Color _changeTextColor(int? diff) {
    if (diff == null || diff == 0) return _Palette.gray;
    if (diff > 0) return _Palette.green;
    return _Palette.red;
  }

  (String label, Color color) _tierInfo(int score) {
    if (score >= 800) return ('Xuất sắc ($score)', _Palette.green);
    if (score >= 740) return ('Rất tốt ($score)', _Palette.green);
    if (score >= 670) return ('Tốt ($score)', _Palette.teal);
    if (score >= 580) return ('Trung bình ($score)', _Palette.amber);
    return ('Thấp ($score)', _Palette.red);
  }

  ScoreFactorModel? _findFactor(CreditScoreModel item, String key) {
    for (final f in item.breakdown) {
      if (f.key == key) return f;
    }
    return null;
  }

  String _shortFactorValue(String key, ScoreFactorModel? factor) {
    if (factor == null) return '-';
    final v = factor.result;
    final isWhole = v == v.roundToDouble();

    switch (key) {
      case 'payment':
      case 'utilization':
        return isWhole ? '${v.toInt()}%' : '${v.toStringAsFixed(0)}%';
      case 'age':
        return isWhole ? '${v.toInt()} năm' : '${v.toStringAsFixed(1)} năm';
      case 'mix':
        final count = v.round().toString().padLeft(2, '0');
        return '$count loại hình';
      case 'new':
        return '${v.round()} yêu cầu';
      default:
        return isWhole ? v.toInt().toString() : v.toStringAsFixed(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Palette.background,
      appBar: AppBar(
        backgroundColor: _Palette.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _Palette.navy),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: _Palette.navy),
            onPressed: () => _controller.loadHistory(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: _Palette.navy,
              child: const Icon(
                Icons.person,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final ascendingHistory = _sortAscendingByTime(_controller.history);
          final descendingHistory = ascendingHistory.reversed.toList();

          final latest = widget.latestScore ??
              (ascendingHistory.isNotEmpty ? ascendingHistory.last : null);
          final latestScoreVal = latest?.score ?? 0;
          final (tierLabel, tierColor) = _tierInfo(latestScoreVal);

          int? totalTrendDiff;
          if (ascendingHistory.length >= 2) {
            totalTrendDiff =
                ascendingHistory.last.score - ascendingHistory.first.score;
          } else if (ascendingHistory.length == 1) {
            totalTrendDiff = _parseChange(ascendingHistory.last.change);
          }

          final trendColor = totalTrendDiff == null || totalTrendDiff == 0
              ? _Palette.gray
              : (totalTrendDiff > 0 ? _Palette.green : _Palette.red);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tiêu đề màn hình
                const Text(
                  'Lịch sử điểm tín dụng',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _Palette.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Theo dõi biến động điểm tín dụng qua từng kỳ đánh giá và phân tích tác động',
                  style: TextStyle(
                    fontSize: 12,
                    color: _Palette.gray,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),

                // Card tóm tắt điểm hiện tại + kỳ cập nhật
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _Palette.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _Palette.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _Palette.tealSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.speed,
                          color: _Palette.teal,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  latest != null ? '$latestScoreVal' : '--',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: _Palette.navy,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Text(
                                  '/850',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _Palette.gray,
                                  ),
                                ),
                              ],
                            ),
                            if (totalTrendDiff != null) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    totalTrendDiff > 0
                                        ? Icons.trending_up
                                        : (totalTrendDiff < 0
                                            ? Icons.trending_down
                                            : Icons.trending_flat),
                                    size: 14,
                                    color: trendColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${totalTrendDiff > 0 ? '+$totalTrendDiff' : '$totalTrendDiff'} điểm qua các kỳ đánh giá',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: trendColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Kỳ cập nhật',
                            style: TextStyle(
                              fontSize: 11,
                              color: _Palette.gray,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDateLabel(
                              latest?.calculatedAt,
                              withPrefix: false,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _Palette.navy,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Card Biểu đồ xu hướng + Thang đo xếp hạng
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _Palette.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _Palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Biểu đồ xu hướng',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _Palette.navy,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _Palette.surfaceSoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _Palette.border),
                            ),
                            child: const Text(
                              '5 lần gần nhất',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _Palette.gray,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 135,
                        width: double.infinity,
                        child: ascendingHistory.isEmpty
                            ? const Center(
                                child: Text(
                                  'Chưa có dữ liệu biểu đồ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _Palette.gray,
                                  ),
                                ),
                              )
                            : CustomPaint(
                                painter: _HistoryLineChartPainter(
                                  points: ascendingHistory,
                                ),
                              ),
                      ),
                      const Divider(height: 20, color: _Palette.divider),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Thang đo xếp hạng',
                            style: TextStyle(
                              fontSize: 11,
                              color: _Palette.gray,
                            ),
                          ),
                          Text(
                            latest != null
                                ? 'Bạn đang ở bậc: $tierLabel'
                                : 'Chưa có xếp hạng',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: latest != null ? tierColor : _Palette.gray,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _TierScaleBar(score: latest != null ? latestScoreVal : null),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Tiêu đề danh sách Lịch sử đánh giá
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lịch sử đánh giá',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _Palette.navy,
                      ),
                    ),
                    Text(
                      'Dữ liệu 5 lần đánh giá gần nhất',
                      style: TextStyle(
                        fontSize: 11,
                        color: _Palette.gray,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (_controller.isLoadingHistory)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controller.errorMessage != null &&
                    descendingHistory.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _Palette.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _Palette.border),
                    ),
                    child: Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  )
                else if (descendingHistory.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _Palette.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _Palette.border),
                    ),
                    child: const Text(
                      'Chưa có lịch sử đánh giá điểm tín dụng nào.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: _Palette.gray,
                      ),
                    ),
                  )
                else
                  ...descendingHistory.map((item) {
                    final diff = _parseChange(item.change);
                    final payment = _findFactor(item, 'payment');
                    final utilization = _findFactor(item, 'utilization');
                    final age = _findFactor(item, 'age');
                    final mix = _findFactor(item, 'mix');
                    final newCredit = _findFactor(item, 'new');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _Palette.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _Palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Text(
                                _formatDateLabel(item.calculatedAt),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _Palette.navy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _changeBgColor(diff),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _formatChangeBadge(diff),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _changeTextColor(diff),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              RichText(
                                text: TextSpan(
                                  text: '${item.score}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: _Palette.navy,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: '/850',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _Palette.gray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _FactorMiniTile(
                                  title: 'Thanh toán',
                                  value: _shortFactorValue('payment', payment),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _FactorMiniTile(
                                  title: 'Hạn mức',
                                  value: _shortFactorValue(
                                    'utilization',
                                    utilization,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _FactorMiniTile(
                                  title: 'Thâm niên',
                                  value: _shortFactorValue('age', age),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Expanded(
                                child: _FactorMiniTile(
                                  title: 'Cơ cấu tín dụng',
                                  value: _shortFactorValue('mix', mix),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _FactorMiniTile(
                                  title: 'Yêu cầu tín dụng mới',
                                  value: _shortFactorValue('new', newCredit),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 4),

                // Card lưu ý Chuẩn hóa dữ liệu
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _Palette.tealSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _Palette.teal.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: _Palette.teal,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chuẩn hóa dữ liệu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _Palette.navy,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Dữ liệu điểm tín dụng phản ánh mô hình chấm điểm nội bộ mô phỏng chuẩn CIC nhằm hỗ trợ người dùng theo dõi và nâng cao kỷ luật tài chính cá nhân.',
                              style: TextStyle(
                                fontSize: 11,
                                color: _Palette.gray,
                                height: 1.4,
                              ),
                            ),
                          ],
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

class _FactorMiniTile extends StatelessWidget {
  final String title;
  final String value;

  const _FactorMiniTile({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: _Palette.surfaceSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _Palette.border),
      ),
      child: Column(
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: _Palette.gray,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _Palette.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _TierScaleBar extends StatelessWidget {
  final int? score;

  const _TierScaleBar({required this.score});

  int? _activeIndex(int? s) {
    if (s == null) return null;
    if (s >= 800) return 4;
    if (s >= 740) return 3;
    if (s >= 670) return 2;
    if (s >= 580) return 1;
    return 0;
  }

  Color _tierColorByIndex(int index) {
    switch (index) {
      case 0:
        return _Palette.red;
      case 1:
        return _Palette.amber;
      case 2:
        return _Palette.teal;
      case 3:
      case 4:
      default:
        return _Palette.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    const baseLabels = ['<580', '580-669', '670-739', '740-799', '800+'];
    final activeIdx = _activeIndex(score);

    return Column(
      children: [
        Row(
          children: [
            for (int i = 0; i < baseLabels.length; i++) ...[
              Expanded(
                child: Container(
                  height: activeIdx == i ? 7 : 5,
                  decoration: BoxDecoration(
                    color: activeIdx == i
                        ? _tierColorByIndex(i)
                        : _tierColorByIndex(i).withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (i < baseLabels.length - 1) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < baseLabels.length; i++)
              Text(
                activeIdx == i ? '${baseLabels[i]} (Hiện tại)' : baseLabels[i],
                style: TextStyle(
                  fontSize: 9,
                  fontWeight:
                      activeIdx == i ? FontWeight.w700 : FontWeight.w400,
                  color: activeIdx == i ? _tierColorByIndex(i) : _Palette.gray,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HistoryLineChartPainter extends CustomPainter {
  final List<CreditScoreModel> points;

  static const double _minScale = 300.0;
  static const double _maxScale = 850.0;

  _HistoryLineChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPad = 22.0;
    const bottomPad = 10.0;
    const sidePad = 20.0;

    final chartWidth = (size.width - sidePad * 2).clamp(1.0, double.infinity);
    final chartHeight =
        (size.height - topPad - bottomPad).clamp(1.0, double.infinity);

    // Đường lưới tham chiếu nhẹ theo thang điểm 300 - 850
    final gridPaint = Paint()
      ..color = _Palette.divider
      ..strokeWidth = 1.0;
    for (final ratio in const [0.0, 0.5, 1.0]) {
      final gy = topPad + chartHeight * ratio;
      canvas.drawLine(
        Offset(sidePad, gy),
        Offset(sidePad + chartWidth, gy),
        gridPaint,
      );
    }

    final stepX = points.length > 1 ? chartWidth / (points.length - 1) : 0.0;
    final offsets = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final scoreVal = points[i].score.toDouble();
      final norm = ((scoreVal - _minScale) / (_maxScale - _minScale))
          .clamp(0.0, 1.0);
      final x = points.length > 1 ? sidePad + i * stepX : size.width / 2;
      final y = topPad + chartHeight * (1.0 - norm);
      offsets.add(Offset(x, y));
    }

    // Vùng gradient dưới đường biểu đồ (Teal)
    if (offsets.length > 1) {
      final fillPath = Path()
        ..moveTo(offsets.first.dx, topPad + chartHeight);
      for (final pt in offsets) {
        fillPath.lineTo(pt.dx, pt.dy);
      }
      fillPath
        ..lineTo(offsets.last.dx, topPad + chartHeight)
        ..close();

      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _Palette.teal.withValues(alpha: 0.18),
          _Palette.teal.withValues(alpha: 0.01),
        ],
      );

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = gradient.createShader(
            Rect.fromLTWH(0, topPad, size.width, chartHeight),
          ),
      );
    }

    // Đường nối các kỳ (Teal)
    if (offsets.length > 1) {
      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        linePath.lineTo(offsets[i].dx, offsets[i].dy);
      }

      canvas.drawPath(
        linePath,
        Paint()
          ..color = _Palette.teal
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Vẽ từng điểm và nhãn giá trị phía trên
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < offsets.length; i++) {
      final pt = offsets[i];
      final diff =
          int.tryParse(points[i].change?.replaceAll('+', '') ?? '') ?? 0;
      final isDrop = diff < 0;
      final isLast = i == offsets.length - 1;
      final dotColor = diff < 0
    ? _Palette.red
    : (diff > 0 ? _Palette.green : _Palette.gray);

final labelColor = diff < 0
    ? _Palette.red
    : (diff > 0 ? _Palette.green : _Palette.navy);
      canvas.drawCircle(
        pt,
        isLast ? 5.2 : 4.0,
        Paint()..color = dotColor,
      );
      canvas.drawCircle(
        pt,
        2.0,
        Paint()..color = Colors.white,
      );

      tp.text = TextSpan(
        text: '${points[i].score}',
        style: TextStyle(
          fontSize: 10,
          fontWeight: isLast || isDrop ? FontWeight.w700 : FontWeight.w600,
        color: labelColor,
        ),
      );
      tp.layout();
      final dx = (pt.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      final dy = (pt.dy - tp.height - 6).clamp(0.0, size.height - tp.height);
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _HistoryLineChartPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}