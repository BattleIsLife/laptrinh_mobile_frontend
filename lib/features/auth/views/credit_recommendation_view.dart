
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/credit_score_controller.dart';
import '../models/credit_score_model.dart';
class _RecPalette {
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

  static const greenSoft = Color(0xFFE7F6EE);
  static const amberSoft = Color(0xFFFCF3E6);
  static const redSoft = Color(0xFFFDECEC);
  static const tealSoft = Color(0xFFE6F4F1);
}

class CreditRecommendationView extends StatefulWidget {
  final int? scoreId;
  final CreditScoreController? controller;

  const CreditRecommendationView({
    super.key,
    this.scoreId,
    this.controller,
  });

  @override
  State<CreditRecommendationView> createState() =>
      _CreditRecommendationViewState();
}

class _CreditRecommendationViewState
    extends State<CreditRecommendationView> {
  late final CreditScoreController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();

    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CreditScoreController();

    final scoreId = widget.scoreId;
    if (scoreId != null) {
      _controller.loadRecommendations(scoreId);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  (String label, Color accent, Color bg) _priorityStyle(
    String priority,
  ) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return (
          '• ƯU TIÊN CAO',
          _RecPalette.red,
          _RecPalette.redSoft,
        );
      case 'MEDIUM':
        return (
          '• ƯU TIÊN TRUNG BÌNH',
          _RecPalette.amber,
          _RecPalette.amberSoft,
        );
      case 'LOW':
      default:
        return (
          '• ƯU TIÊN THẤP',
          _RecPalette.teal,
          _RecPalette.tealSoft,
        );
    }
  }

  IconData _typeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PAYMENT':
        return Icons.verified_outlined;
      case 'UTILIZATION':
        return Icons.credit_card_off_outlined;
      case 'AGE':
        return Icons.history_toggle_off;
      case 'MIX':
        return Icons.account_tree_outlined;
      case 'NEW':
        return Icons.add_card_outlined;
      default:
        return Icons.lightbulb_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _RecPalette.background,
      appBar: AppBar(
        backgroundColor: _RecPalette.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: _RecPalette.navy,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: _RecPalette.navy,
            ),
            onPressed: () {
              final scoreId = widget.scoreId;
              if (scoreId != null) {
                _controller.loadRecommendations(scoreId);
              }
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: _RecPalette.navy,
              child: Icon(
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
          final items = _controller.recommendations;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Gợi ý cải thiện điểm tín dụng',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _RecPalette.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Biến kết quả đánh giá thành hành động cụ thể để tối ưu điểm số và nâng cao uy tín tín dụng.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _RecPalette.gray,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),

                if (widget.scoreId == null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _RecPalette.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _RecPalette.border,
                      ),
                    ),
                    child: const Text(
                      'Không tìm thấy mã kỳ đánh giá tín dụng.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: _RecPalette.gray,
                      ),
                    ),
                  )
                else if (_controller.isLoadingRecommendations)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_controller.errorMessage != null &&
                    items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _RecPalette.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _RecPalette.border,
                      ),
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
                else if (items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _RecPalette.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _RecPalette.border,
                      ),
                    ),
                    child: const Text(
                      'Hiện chưa có khuyến nghị nào cho kỳ đánh giá này.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: _RecPalette.gray,
                      ),
                    ),
                  )
                else
                  ...items.map((rec) {
                    final (
                      badgeText,
                      accentColor,
                      badgeBg,
                    ) = _priorityStyle(rec.priority);

                    final hasTarget = rec.target.trim().isNotEmpty;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: _RecPalette.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _RecPalette.border,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 4,
                                color: accentColor,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: badgeBg,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Icon(
                                              _typeIcon(rec.type),
                                              size: 18,
                                              color: accentColor,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  rec.title,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w800,
                                                    color:
                                                        _RecPalette.navy,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Container(
                                                  padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: badgeBg,
                                                    borderRadius:
                                                        BorderRadius
                                                            .circular(8),
                                                  ),
                                                  child: Text(
                                                    badgeText,
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: accentColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      if (hasTarget) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          padding:
                                              const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color:
                                                _RecPalette.surfaceSoft,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _RecPalette.border,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.flag_outlined,
                                                size: 16,
                                                color: _RecPalette.gray,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  'Mục tiêu: ${rec.target}',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color:
                                                        _RecPalette.gray,
                                                    fontWeight:
                                                        FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      const SizedBox(height: 10),
                                      Text(
                                        rec.content,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: _RecPalette.gray,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
