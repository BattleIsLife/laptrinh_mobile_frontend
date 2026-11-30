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
      expect(recs.map((e) => e.ruleCode), containsAll(['DEBT01', 'SAVE01', 'CASH01', 'EMG01']));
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

    test('HealthScoreController reEvaluate updates data and recommendations', () async {
      final controller = HealthScoreController(
        service: MockHealthScoreService(delay: Duration.zero),
        initialMonth: 2,
        initialYear: 2026,
      );

      await controller.fetchHealthScore();
      expect(controller.data?.healthScore, 65.0);
      expect(controller.recommendations.length, 4);

      final ok = await controller.reEvaluate();
      expect(ok, isTrue);
      expect(controller.isReEvaluating, isFalse);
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
  });

  group('Widget tests', () {
    testWidgets('HealthScoreView renders re-evaluate and recommendations', (tester) async {
      final controller = HealthScoreController(
        service: MockHealthScoreService(delay: Duration.zero),
        initialMonth: 1,
        initialYear: 2026,
      );

      await tester.pumpWidget(
        MaterialApp(home: HealthScoreView(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đánh giá lại'), findsWidgets);
      expect(find.text('Sinh khuyến nghị'), findsNothing);

      await tester.tap(find.text('Đánh giá lại').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Đã đánh giá lại điểm sức khỏe tài chính'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('KHUYẾN NGHỊ TÀI CHÍNH'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('KHUYẾN NGHỊ TÀI CHÍNH'), findsOneWidget);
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
      await tester.runAsync(() => controller.loadMoreSavings());
      await tester.pump();
      expect(find.textContaining('Trang 2/2'), findsOneWidget);
    });
  });
}
