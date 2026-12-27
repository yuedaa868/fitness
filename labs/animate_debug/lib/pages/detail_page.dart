import 'package:flutter/material.dart';

import '../models/favorite_item.dart';
import '../widgets/favorite_cover.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item, this.simulateError = false});

  final FavoriteItem item;
  final bool simulateError;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _loading = true;
  String? _error;
  bool _simulateError = false;

  @override
  void initState() {
    super.initState();
    _simulateError = widget.simulateError;
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _load();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    try {
      if (_simulateError) {
        throw Exception('网络未连接，无法加载详情');
      }
      setState(() => _loading = false);
      _fadeController.forward(from: 0);
    } catch (e) {
      // 接住异常后必须切换到界面错误态，不能只打印日志让页面白屏。
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  void _retry() {
    setState(() => _simulateError = false);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: <Widget>[
          PopupMenuButton<String>(
            tooltip: '详情页演示操作',
            onSelected: (value) {
              if (value == 'fail') {
                setState(() => _simulateError = true);
                _load();
              }
            },
            itemBuilder: (_) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(value: 'fail', child: Text('模拟断网加载失败（演示）')),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              children: <Widget>[
                Hero(
                  tag: 'favorite-${item.id}',
                  child: FavoriteCover(item: item, size: 220),
                ),
                const SizedBox(height: 20),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  item.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                if (_error != null) _errorBar(context) else _content(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const Key('detailErrorBar'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '加载失败：$_error',
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonalIcon(
            key: const Key('retryButton'),
            onPressed: _retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          children: <Widget>[
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在加载收藏内容…'),
          ],
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('为什么值得收藏', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              const Text(
                '这个页面演示了两件事：一是 Hero 让列表封面和详情封面使用同一个 tag，'
                '转场时元素会从列表位置平滑飞越到详情页；二是进入详情前模拟异步加载，'
                '加载失败时显示可重试的错误条，而不是留下白屏。',
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(label: Text('# ${widget.item.tag}')),
                  const Chip(label: Text('Hero 唯一 tag')),
                  const Chip(label: Text('FadeTransition 渐显')),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '提示：右上角菜单可以模拟断网，验证“错误提示 + 重试”闭环。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
