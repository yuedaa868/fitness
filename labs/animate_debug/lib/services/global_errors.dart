import 'package:flutter/foundation.dart';

/// 全局异常总线：main 中注册的 FlutterError.onError 与
/// PlatformDispatcher.instance.onError 都把错误送到这里，由 App 顶层统一展示。
class GlobalErrorBus {
  GlobalErrorBus._();

  static final GlobalErrorBus instance = GlobalErrorBus._();
  final ValueNotifier<String?> message = ValueNotifier<String?>(null);

  void report(Object error) {
    final text = error.toString();
    message.value = text.length > 160 ? '${text.substring(0, 160)}…' : text;
    debugPrint('[global-error] $text');
  }

  void clear() => message.value = null;
}
