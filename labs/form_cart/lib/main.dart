import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart_model.dart';
import 'pages/cart_page.dart';
import 'pages/login_page.dart';

/// 验收参数：`--demo=login_error` 打开带错误的登录页，`--demo=cart` 预置购物车。
String _argValue(List<String> args, String key) {
  final prefix = '--$key=';
  for (final arg in args) {
    if (arg.startsWith(prefix)) return arg.substring(prefix.length);
  }
  return '';
}

String _demoFrom(List<String> args) {
  final fromArgs = _argValue(args, 'demo');
  if (fromArgs.isNotEmpty) return fromArgs;
  // 桌面端直接运行 exe 时，Flutter 引擎会接管 --demo 参数；验收时用环境变量即可。
  return Platform.environment['APP_DEMO'] ?? '';
}

void main(List<String> args) {
  runApp(FormCartApp(demo: _demoFrom(args)));
}

class FormCartApp extends StatelessWidget {
  const FormCartApp({super.key, this.demo = ''});

  final String demo;

  @override
  Widget build(BuildContext context) {
    final showCart = demo == 'cart';
    return ChangeNotifierProvider<CartModel>(
      create: (_) {
        final model = CartModel();
        if (showCart) model.seedForDemo();
        return model;
      },
      child: MaterialApp(
        title: 'Form & Cart',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006A60)),
        ),
        initialRoute: showCart ? '/cart' : '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/cart':
              return MaterialPageRoute<void>(
                settings: RouteSettings(
                  name: '/cart',
                  arguments:
                      settings.arguments ?? (showCart ? '20251060268' : '未记录'),
                ),
                builder: (_) => const CartPage(),
              );
            case '/':
            default:
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) =>
                    LoginPage(prefillInvalid: demo == 'login_error'),
              );
          }
        },
      ),
    );
  }
}
