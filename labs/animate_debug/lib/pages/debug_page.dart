import 'package:flutter/material.dart';

import '../services/global_errors.dart';

class DebugPage extends StatefulWidget {
  const DebugPage({super.key, this.autoTrigger = false});

  /// 验收截图用：进入页面后自动触发一次同步异常。
  final bool autoTrigger;

  @override
  State<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends State<DebugPage> {
  void _triggerSync() {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: StateError('演示：同步框架异常已进入全局通道'),
        library: 'animate_debug demo',
      ),
    );
  }

  void _triggerAsync() {
    Future<void>.delayed(
      Duration.zero,
      () => throw StateError('演示：异步异常已进入全局通道'),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.autoTrigger) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _triggerSync();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('动画与异常调试')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '问题 1：列表重建与动画对象',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        '列表卡片不创建 AnimationController，收藏心跳使用 AnimatedScale '
                        '与 AnimatedContainer 隐式动画；整个列表页 0 个控制器。'
                        '详情页只有 1 个控制器用于 FadeTransition，并在 dispose 中释放。',
                      ),
                      const SizedBox(height: 12),
                      const _CheckLine('itemBuilder 内 new 控制器：已消除'),
                      const _CheckLine('AnimationController.dispose：已配对'),
                      const _CheckLine('Hero tag：按条目 id 生成，避免同屏重复'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '问题 2：异步失败的界面闭环',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'FlutterError.onError 接同步框架异常，'
                        'PlatformDispatcher.instance.onError 接未捕获异步异常；'
                        '详情页自己的加载失败则落到界面错误条并提供重试。',
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: _triggerSync,
                            icon: const Icon(Icons.warning_amber_rounded),
                            label: const Text('触发同步框架异常'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _triggerAsync,
                            icon: const Icon(Icons.bolt_rounded),
                            label: const Text('触发异步异常'),
                          ),
                          TextButton.icon(
                            onPressed: GlobalErrorBus.instance.clear,
                            icon: const Icon(Icons.clear_rounded),
                            label: const Text('清空顶部错误条'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: colors.surfaceContainerHigh,
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    '验收方法：点击上面两个按钮，编辑器控制台输出 [global-error]，'
                    '页面顶部出现统一错误条；再进入任意详情页，用右上角菜单模拟断网，'
                    '确认出现“加载失败 + 重试”而不是白屏。',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
