import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/theme/app_theme.dart';

class FinancialHealthCard extends StatelessWidget {
  const FinancialHealthCard({super.key});
  @override
  Widget build(BuildContext context) {
    const int score = 82;
    const String scoreLabel = 'Tốt';
    const String scoreDiff = '+4 điểm';
    const String healthLabel = 'Rất tích cực';
    final List<FlSpot> spots = const [
      FlSpot(0, 75),
      FlSpot(1, 76),
      FlSpot(2, 77),
      FlSpot(3, 78),
      FlSpot(4, 79),
      FlSpot(5, 82),
    ];
    final List<String> xLabels = const [
      'T5 (75)',
      'T6 (76)',
      'T7 (77)',
      'T8 (78)',
      'T9 (79)',
      'T9 (82)',
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_outline,
                      color: Color(0xFF2563EB),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Sức khoẻ tài chính',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  healthLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Text(
                    '/100',
                    style: TextStyle(fontSize: 18, color: AppTheme.textMuted),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      scoreLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.trending_up,
                    size: 14,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    scoreDiff,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 120, //cần giới hạn chart nếu không chart sẽ không biết chiều cao bao nhiêu
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false), //tắt lướt xung quanh
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ), // ← tắt label trên
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= xLabels.length) {
                          return const SizedBox.shrink(); // widget rỗng
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            xLabels[index],
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    //list danh sách các điểm
                    spots: spots,
                    isCurved: true, // vẽ đường cong
                    color: Color(0xFF2563EB),
                    barWidth: 2.5, //độ dày đường
                    // đầu đường bo tròn
                    isStrokeCapRound: true,
                    // chỉ hiện chấm tròn ở điểm CUỐI
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, barData) => spot.x == spots.last.x,
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF2563EB)
                              .withValues(alpha: 0.15), // xanh nhạt ở trên
                          Color(0xFF2563EB)
                              .withValues(alpha: 0.0), // trong suốt ở dưới
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
