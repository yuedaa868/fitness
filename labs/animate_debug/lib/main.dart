import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'models/favorite_item.dart';
import 'pages/debug_page.dart';
import 'pages/detail_page.dart';
import 'pages/favorites_page.dart';
import 'services/global_errors.dart';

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
  return Platform.environment['APP_DEMO'] ?? '';
}

void main(List<String> args) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    GlobalErrorBus.instance.report(details.exception);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    GlobalErrorBus.instance.report(error);
    return true;
  };
  runApp(AnimateDebugApp(demo: _demoFrom(args)));
}

class AnimateDebugApp extends StatelessWidget {
  const AnimateDebugApp({super.key, this.demo = ''});

  final String demo;

  Widget get _home => switch (demo) {
    'detail' => DetailPage(item: demoItems.first),
    'detail_error' => DetailPage(item: demoItems.first, simulateError: true),
    'debug' => const DebugPage(),
    'debug_error' => const DebugPage(autoTrigger: true),
    _ => const FavoritesPage(),
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animate & Debug',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE65100)),
      ),
      builder: (context, child) {
        return Stack(
          children: <Widget>[
            child ?? const SizedBox.shrink(),
            ValueListenableBuilder<String?>(
              valueListenable: GlobalErrorBus.instance.message,
              builder: (context, message, _) {
                if (message == null) return const SizedBox.shrink();
                final colors = Theme.of(context).colorScheme;
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Material(
                      color: colors.error,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.error_outline_rounded,
                              color: colors.onError,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '全局异常已捕获：$message',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: colors.onError),
                              ),
                            ),
                            // 不用 IconButton.tooltip：这个错误条位于 Navigator/Overlay 之上，
                            // Tooltip 会因找不到 Overlay 而报错。
                            IconButton(
                              onPressed: GlobalErrorBus.instance.clear,
                              icon: Icon(
                                Icons.close_rounded,
                                color: colors.onError,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
      home: _home,
    );
  }
}
