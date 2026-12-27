import 'package:flutter/material.dart';

import '../models/favorite_item.dart';
import '../widgets/favorite_cover.dart';
import 'debug_page.dart';
import 'detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  /// 收藏状态放在页面级；每个卡片只通过参数接收布尔值。
  final Set<String> _favoriteIds = <String>{'f1', 'f3', 'f5'};

  void _toggleFavorite(FavoriteItem item) {
    setState(() {
      if (!_favoriteIds.add(item.id)) _favoriteIds.remove(item.id);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 900),
          content: Text(
            _favoriteIds.contains(item.id)
                ? '已收藏「${item.title}」（隐式动画心跳）'
                : '已取消收藏「${item.title}」',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的收藏 · 长按试试'),
        actions: <Widget>[
          IconButton(
            tooltip: '动画与异常调试',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const DebugPage())),
            icon: const Icon(Icons.bug_report_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            itemCount: demoItems.length,
            itemBuilder: (context, index) {
              final item = demoItems[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FavoriteCard(
                  item: item,
                  favorite: _favoriteIds.contains(item.id),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DetailPage(item: item),
                    ),
                  ),
                  onLongPress: () => _toggleFavorite(item),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
          child: Text(
            '提示：长按卡片切换收藏，点击进入详情查看 Hero 封面与渐显内容。',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.item,
    required this.favorite,
    required this.onTap,
    required this.onLongPress,
  });

  final FavoriteItem item;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: favorite
              ? colors.primaryContainer
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: favorite ? colors.primary : colors.outlineVariant,
            width: favorite ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Hero(
              // 每个条目使用唯一 tag，避免 Hero 配对错位。
              tag: 'favorite-${item.id}',
              child: FavoriteCover(item: item, size: 68),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        item.tag,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: colors.onSecondaryContainer),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedScale(
              scale: favorite ? 1.2 : 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(
                favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 28,
                color: favorite ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
