import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/health_score/controllers/health_score_controller.dart';
import 'package:frontend/features/health_score/models/health_score_model.dart';
import 'package:frontend/features/health_score/services/mock_health_score_service.dart';
import 'package:frontend/features/health_score/views/health_score_view.dart';
import 'package:frontend/features/saving/controllers/saving_controller.dart';
import 'package:frontend/features/saving/services/mock_saving_service.dart';
import 'package:frontend/features/saving/views/savings_view.dart';

void main() {
  group('HealthScoreModel rule evaluation & recommendations', () {
    test('generates positive rules for optimal metrics', () {
      const model = HealthScoreModel(
        healthScore: 100,
        message: '',
        dti: HealthMetricModel(result: 0, message: ''),
        savingRate: HealthMetricModel(result: 40, message: ''),
        emergencyFundMonths: HealthMetricModel(result: 6, message: ''),
        cashflowRecent: CashflowMetricModel(
          result: [100000, 200000, 300000],
          message: '',
        ),
      );

      final recs = model.generateRecommendations();
      expect(recs.length, 4);
      expect(recs.map((e) => e.ruleCode).toList(), ['EMG01', 'DEBT01', 'CASH01', 'SAVE01']);
      expect(recs.every((e) => e.priority == HealthRecommendationPriority.positive), isTrue);
      expect(recs.every((e) => e.score == 100), isTrue);
    });

    test('generates missing-data rules and sorts high priority before info', () {
      const model = HealthScoreModel(
        healthScore: null,
        message: 'Thiếu dữ liệu tính toán',
        dti: HealthMetricModel(result: 55, message: ''),
        savingRate: HealthMetricModel(result: null, message: ''),
        emergencyFundMonths: HealthMetricModel(result: null, message: ''),
        cashflowRecent: CashflowMetricModel(result: [null, 100, 200], message: ''),
      );

      final recs = model.generateRecommendations();
      expect(recs.first.ruleCode, 'DEBT05');
      expect(recs.first.priority, HealthRecommendationPriority.high);
      expect(recs.first.score, 10);

      expect(
        recs.skip(1).map((e) => e.ruleCode),
        containsAll(['SAVE06', 'EMG06', 'CASH05']),
      );
      expect(
        recs.skip(1).every((e) => e.priority == HealthRecommendationPriority.info),
        isTrue,
      );
    });

    test('parses score_breakdown and data wrapper from API response', () {
      final detail = HealthScoreModel.fromJson({
        'status': 'success',
        'data': {
          'id': 5,
          'score': 80,
          'risk_level': 'LOW',
          'priority': 'LOW',
          'title': 'Tình hình chấm điểm sức khỏe tài chính ngày 05-12-2026 - Ổn định',
          'content': 'Điểm sức khỏe tài chính của bạn đạt 80/100.',
          'calculated_at': '2026-12-05T10:10:07.000Z',
          'score_breakdown': {
            'dti': {'result': 18.57, 'message': 'DTI tốt'},
            'saving_rate': {'result': 0.72, 'message': 'Tiết kiệm thấp'},
            'cashflow_recent': {
              'result': [25050000, 17600000, 20700000],
              'message': 'Dòng tiền ổn định',
            },
            'emergency_fund_months': {'result': 47.24, 'message': 'Quỹ dự phòng tốt'},
          },
        },
      });

      expect(detail.id, 5);
      expect(detail.healthScore, 80);
      expect(detail.title, contains('Ổn định'));
      expect(detail.message, 'Điểm sức khỏe tài chính của bạn đạt 80/100.');
      expect(detail.dti.result, 18.57);
      expect(detail.savingRate.result, 0.72);
      expect(detail.emergencyFundMonths.result, 47.24);
      expect(detail.cashflowRecent.result.length, 3);
    });

    test('HealthScoreController loads history, switches record, and reEvaluates', () async {
      final controller = HealthScoreController(
        service: MockHealthScoreService(delay: Duration.zero),
      );

      await controller.fetchHealthScore();
      expect(controller.history.length, 3);
      expect(controller.selectedHistoryId, 5);
      expect(controller.data?.healthScore, 79.5);
      expect(controller.recommendations.length, 4);

      await controller.selectHistoryItem(3);
      expect(controller.selectedHistoryId, 3);
      expect(controller.data?.healthScore, 30.0);

      final ok = await controller.reEvaluate();
      expect(ok, isTrue);
      expect(controller.isReEvaluating, isFalse);
      expect(controller.history.length, 4);
      expect(controller.data?.healthScore, 84.5);
      expect(controller.recommendations.length, 4);
    });
  });

  group('SavingController pagination', () {
    test('loads page 1 then loads page 2 with loadMoreSavings', () async {
      final controller = SavingController(
        service: MockSavingService(delay: Duration.zero),
      );

      await controller.fetchSavings();
      expect(controller.currentPage, 1);
      expect(controller.totalPages, 2);
      expect(controller.savings.length, 10);
      expect(controller.hasMore, isTrue);

      await controller.loadMoreSavings();
      expect(controller.currentPage, 2);
      expect(controller.savings.length, 12);
      expect(controller.hasMore, isFalse);
    });

    test('adds emergency goal without target date and clears date on update', () async {
      final controller = SavingController(
        service: MockSavingService(delay: Duration.zero),
      );

      final added = await controller.addSaving(
        name: 'Quỹ dự phòng khẩn cấp',
        targetAmountText: '10000000',
        monthlyContributionText: '1000000',
        targetDateText: '',
      );
      expect(added, isTrue);

      await controller.loadMoreSavings();
      final created = controller.savings.last;
      expect(created.name, 'Quỹ dự phòng khẩn cấp');
      expect(created.isEmergency, isTrue);

      final datedGoal = controller.savings.firstWhere((g) => !g.isEmergency);
      final updated = await controller.updateSaving(
        savingId: datedGoal.id,
        name: datedGoal.name,
        targetAmountText: datedGoal.targetAmount.toStringAsFixed(0),
        monthlyContributionText:
            datedGoal.monthlyContribution.toStringAsFixed(0),
        targetDateText: '',
        status: datedGoal.status,
        currentAmount: datedGoal.currentAmount,
      );
      expect(updated, isTrue);
      final refreshed =
          controller.savings.firstWhere((g) => g.id == datedGoal.id);
      expect(refreshed.isEmergency, isTrue);
    });
  });

  group('Widget tests', () {
    testWidgets('HealthScoreView renders history, general & individual recommendations', (tester) async {
      final controller = HealthScoreController(
        service: MockHealthScoreService(delay: Duration.zero),
      );

      await tester.pumpWidget(
        MaterialApp(home: HealthScoreView(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lịch sử đánh giá'), findsOneWidget);
      expect(find.text('KHUYẾN NGHỊ CHUNG'), findsOneWidget);
      expect(find.text('CHỈ SỐ THÀNH PHẦN'), findsOneWidget);
      expect(find.text('Đánh giá lại'), findsWidgets);

      await tester.tap(find.text('Đánh giá lại').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Đã đánh giá lại điểm sức khỏe tài chính'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('KHUYẾN NGHỊ TÀI CHÍNH RIÊNG'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('KHUYẾN NGHỊ TÀI CHÍNH RIÊNG'), findsOneWidget);
    });

    testWidgets('SavingsView renders pagination footer and loads more on tap', (tester) async {
      final controller = SavingController(
        service: MockSavingService(delay: Duration.zero),
      );

      await tester.pumpWidget(
        MaterialApp(home: SavingsView(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('Trang 1/2'), findsOneWidget);
      expect(find.textContaining('Khẩn cấp'), findsWidgets);
      expect(find.textContaining('Lãi suất:'), findsNothing);
      await tester.runAsync(() => controller.loadMoreSavings());
      await tester.pump();
      expect(find.textContaining('Trang 2/2'), findsOneWidget);
    });

    testWidgets('SavingFormView hides interest field and allows empty target date', (tester) async {
      final controller = SavingController(
        service: MockSavingService(delay: Duration.zero),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SavingsView(controller: controller),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thêm mục tiêu'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Lãi suất'), findsNothing);
      expect(find.text('Để trống nếu là mục tiêu khẩn cấp'), findsOneWidget);
    });
  });
}
