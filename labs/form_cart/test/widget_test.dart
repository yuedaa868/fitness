import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_cart/main.dart';
import 'package:form_cart/models/cart_model.dart';
import 'package:form_cart/models/product.dart';
import 'package:form_cart/pages/cart_page.dart';
import 'package:provider/provider.dart';

void main() {
  test('CartModel：数量、总价和跨页角标同源', () {
    final model = CartModel();
    expect(model.totalCount, 0);
    expect(model.totalPrice, 0);

    final keyboard = demoProducts.first;
    model
      ..add(keyboard)
      ..add(keyboard)
      ..toggleFavorite(keyboard);

    expect(model.quantityOf(keyboard.id), 2);
    expect(model.totalCount, 2);
    expect(model.totalPrice, keyboard.price * 2);
    expect(model.isFavorite(keyboard.id), isTrue);

    model
      ..decrease(keyboard)
      ..removeAll(keyboard);
    expect(model.totalCount, 0);
    expect(model.isFavorite(keyboard.id), isFalse);
  });

  testWidgets('登录表单：必填、长度、格式错误均被拦截', (tester) async {
    await tester.pumpWidget(const FormCartApp(demo: 'login_error'));
    await tester.pumpAndSettle();

    expect(find.text('学号应为 10~11 位数字'), findsOneWidget);
    expect(find.text('密码不少于 6 位'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.byKey(const Key('loginButton')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('合法账号可跳转购物车，AppBar 共享角标', (tester) async {
    tester.view.physicalSize = const Size(1280, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FormCartApp());
    await tester.enterText(
      find.byKey(const Key('studentIdField')),
      '20251060268',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), '123456');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('loginButton')));
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('loginButton')))
          .onPressed,
      isNotNull,
      reason: '合法学号和密码应让登录按钮启用',
    );

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.byType(CartPage), findsOneWidget);
    expect(find.textContaining('登录学号：20251060268'), findsOneWidget);

    await tester.tap(find.text('加入购物车').first);
    await tester.pumpAndSettle();
    expect(find.text('已选 1 件'), findsOneWidget);
    expect(find.byType(Badge), findsOneWidget);
  });

  testWidgets('双击收藏、长按删除通过 Provider 更新全局状态', (tester) async {
    await tester.pumpWidget(const FormCartApp(demo: 'cart'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(CartPage));
    final model = context.read<CartModel>();
    final keyboard = demoProducts.first;
    expect(model.quantityOf(keyboard.id), 1);
    expect(model.isFavorite(keyboard.id), isTrue);
    expect(find.text('已选 2 件'), findsOneWidget);

    await tester.tap(find.text('机械键盘'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('机械键盘'));
    await tester.pumpAndSettle();
    expect(model.isFavorite(keyboard.id), isFalse);

    await tester.longPress(find.text('机械键盘'));
    await tester.pumpAndSettle();
    expect(model.quantityOf(keyboard.id), 0);
    expect(find.text('长按已删除「机械键盘」'), findsOneWidget);
  });
}
