import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitness_app/models/body_part.dart';
import 'package:fitness_app/models/exercise_config.dart';
import 'package:fitness_app/pages/detail_page.dart';
import 'package:fitness_app/services/preferences_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(Widget child) => MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        ),
        home: child,
      );

  /// 详情页内容较长，测试时用高一点的视口，避免按钮被懒加载裁掉
  Future<void> pumpDetail(WidgetTester tester, ExerciseConfig config) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap(DetailPage(config: config)));
    await tester.pumpAndSettle();
  }

  testWidgets('详情页按传入配置渲染标题与部位', (WidgetTester tester) async {
    const config = ExerciseConfig(
      id: 'squat',
      name: '深蹲 Squat',
      bodyPart: BodyPart.legs,
      targetSets: 4,
      weightKg: 100,
      reps: 8,
      restSeconds: 150,
    );

    await pumpDetail(tester, config);

    expect(find.text('深蹲 Squat'), findsWidgets);
    expect(find.textContaining('腿部'), findsWidgets);
    expect(find.text('已完成 0 / 4 组'), findsOneWidget);
  });

  testWidgets('完成一组后进度增加并出现休息倒计时', (WidgetTester tester) async {
    const config = ExerciseConfig(
      id: 'bench',
      name: '卧推',
      bodyPart: BodyPart.chest,
      targetSets: 3,
      weightKg: 80,
      reps: 6,
      restSeconds: 60,
    );

    await pumpDetail(tester, config);

    await tester.tap(find.text('完成本组'));
    await tester.pump();

    expect(find.text('已完成 1 / 3 组'), findsOneWidget);
    expect(find.text('⏱ 休息倒计时'), findsOneWidget);

    // 关闭休息浮层，避免定时器泄漏
    await tester.tap(find.text('跳过休息 →'));
    await tester.pumpAndSettle();
  });

  testWidgets('修改重量后立即显示并写入本地', (WidgetTester tester) async {
    const config = ExerciseConfig(
      id: 'bench2',
      name: '卧推',
      bodyPart: BodyPart.chest,
      targetSets: 3,
      weightKg: 80,
      reps: 6,
      restSeconds: 60,
    );

    await pumpDetail(tester, config);

    await tester.tap(find.text('重量'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, '100');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    // 重量卡片用 RichText 渲染"100kg"，所以用 textContaining + findRichText
    expect(find.textContaining('100', findRichText: true), findsWidgets);

    final stored = await PreferencesService.instance.loadExercises();
    expect(
      stored.any((e) => e.id == 'bench2' && e.weightKg == 100),
      isTrue,
    );
  });
}
