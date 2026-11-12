import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const FitnessApp());
}

/// 应用根组件。
///
/// 这里只做两件事：
/// 1. 打开 Material 3（useMaterial3: true 是 Flutter 3.16+ 的默认值）
/// 2. 用 seedColor 生成整套 Material 3 配色（和原型里的 #6750A4 一致）
class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '健身记录',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
        ),
      ),
      home: const HomePage(),
    );
  }
}
