import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitness_app/main.dart';
import 'package:fitness_app/pages/detail_page.dart';
import 'package:fitness_app/services/preferences_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FitnessApp());
    await tester.pumpAndSettle();
  }

  testWidgets('首页展示默认 5 个动作', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.textContaining('卧推'), findsOneWidget);
    expect(find.textContaining('深蹲'), findsOneWidget);
    expect(find.textContaining('硬拉'), findsOneWidget);
    expect(find.textContaining('引体向上'), findsOneWidget);
    expect(find.textContaining('哑铃肩推'), findsOneWidget);
  });

  testWidgets('点击深蹲进入它自己的详情页', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.textContaining('深蹲'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('深蹲 Squat'), findsWidgets);
    expect(find.textContaining('腿部'), findsWidgets);
  });

  testWidgets('新增动作后列表出现并持久化', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('添加动作'));
    await tester.pumpAndSettle();

    // 首页搜索框也是一个 TextField，弹窗里的名称输入框是最后一个
    await tester.enterText(find.byType(TextField).last, '平板支撑');
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    expect(find.text('平板支撑'), findsOneWidget);

    final stored = await PreferencesService.instance.loadExercises();
    expect(stored.any((e) => e.name == '平板支撑'), isTrue);
  });

  testWidgets('左滑删除动作后从列表和本地都消失', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.drag(find.textContaining('哑铃肩推'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(find.text('删除动作'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();

    expect(find.textContaining('哑铃肩推'), findsNothing);

    final stored = await PreferencesService.instance.loadExercises();
    expect(stored.any((e) => e.name.contains('哑铃肩推')), isFalse);
  });

  testWidgets('分类筛选只显示对应部位动作', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('腿部'));
    await tester.pumpAndSettle();

    expect(find.textContaining('深蹲'), findsOneWidget);
    expect(find.textContaining('卧推'), findsNothing);
  });
}
