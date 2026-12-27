import 'package:animate_debug/models/favorite_item.dart';
import 'package:animate_debug/pages/detail_page.dart';
import 'package:animate_debug/pages/favorites_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('收藏列表：长按切换收藏，Hero tag 唯一', (tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: FavoritesPage()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
    final heroes = tester.widgetList<Hero>(find.byType(Hero)).toList();
    expect(heroes.map((hero) => hero.tag).toSet().length, demoItems.length);

    await tester.longPress(find.text('深海呼吸'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(2));
  });

  testWidgets('点击卡片进入详情，Hero 与渐显内容正常', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FavoritesPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('深海呼吸'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('为什么值得收藏'), findsOneWidget);
  });

  testWidgets('详情异步加载失败有错误条，重试后恢复', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DetailPage(item: demoItems.first, simulateError: true)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detailErrorBar')), findsOneWidget);
    expect(find.textContaining('加载失败'), findsOneWidget);

    await tester.tap(find.byKey(const Key('retryButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detailErrorBar')), findsNothing);
    expect(find.text('为什么值得收藏'), findsOneWidget);
  });

  testWidgets('详情页 FadeTransition 控制器能正常释放', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DetailPage(item: demoItems.first)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
