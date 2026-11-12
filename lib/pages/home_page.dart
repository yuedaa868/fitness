import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav.dart';
import '../widgets/body_silhouette.dart';
import 'detail_page.dart';
import 'profile_page.dart';
import 'stats_page.dart';

/// Shell 容器：用 IndexedStack 承载底部 4 个 tab。
///
/// 原来的首页内容拆到 [HomeFeedPage]，这里只负责导航：
///   IndexedStack(
///     index: _tabIndex,
///     children: [HomeFeedPage, StatsPage, DetailPage, ProfilePage],
///   )
///   + AppBottomNav（真正切 tab，而不是 push）
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int tabIndex = 0;

  final List<Widget> _tabs = const [
    HomeFeedPage(),
    StatsPage(),
    DetailPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: _tabs,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: tabIndex,
        onTap: (index) => setState(() => tabIndex = index),
        onAddTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('添加动作（功能开发中）')),
          );
        },
      ),
    );
  }
}

// ============================================================================
// 首页 Feed（原来 HomePage 的全部内容，拆出来放进 Shell 的 index 0）
// ============================================================================

class HomeFeedPage extends StatefulWidget {
  const HomeFeedPage({super.key});

  @override
  State<HomeFeedPage> createState() => _HomeFeedPageState();
}

class _HomeFeedPageState extends State<HomeFeedPage> {
  int _categoryIndex = 0;

  static const List<String> _categories = ['全部', '胸部', '背部', '腿部', '肩部', '手臂'];

  /// 动作数据（静态假数据，不接后端）
  static const List<_Exercise> _allExercises = [
    _Exercise('卧推', BodyPart.chest, '3组 × 10次 · 上次: 2026-11-04'),
    _Exercise('深蹲', BodyPart.legs, '4组 × 12次 · 上次: 2026-11-03'),
    _Exercise('硬拉', BodyPart.back, '5组 × 5次 · 上次: 2026-11-02'),
    _Exercise('引体向上', BodyPart.arms, '3组 × 8次 · 上次: 2026-11-01'),
    _Exercise('哑铃肩推', BodyPart.shoulders, '3组 × 12次 · 上次: 2026-10-30'),
  ];

  List<_Exercise> get _filtered {
    if (_categoryIndex == 0) return _allExercises;
    final Map<int, BodyPart> indexToPart = {
      1: BodyPart.chest,
      2: BodyPart.back,
      3: BodyPart.legs,
      4: BodyPart.shoulders,
      5: BodyPart.arms,
    };
    final target = indexToPart[_categoryIndex]!;
    return _allExercises.where((e) => e.part == target).toList();
  }

  void _openDetail() {
    // Shell 的 index 2 是 DetailPage
    final shell = context.findAncestorStateOfType<HomePageState>();
    shell?.setState(() => shell.tabIndex = 2);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('健身记录'),
        actions: [
          IconButton(
            onPressed: () => _showSnack('添加动作（功能开发中）'),
            icon: const Icon(Icons.add),
            tooltip: '添加动作',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _buildSearchBar(cs),
          _buildCategoryTabs(cs),
          _buildXpCard(cs),
          _buildSectionHeader(cs, '我的动作', '导入动作库 →', () => _showSnack('导入动作库（功能开发中）')),
          ..._buildExerciseList(cs),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showSnack('搜索（功能开发中）'),
        child: Row(
          children: [
            Icon(Icons.search, size: 22, color: cs.onSurfaceVariant),
            const SizedBox(width: 12),
            Text(
              '搜索动作...',
              style: TextStyle(fontSize: 16, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(ColorScheme cs) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List<Widget>.generate(_categories.length, (int i) {
          final bool active = i == _categoryIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () => setState(() => _categoryIndex = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: active ? cs.secondaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: active ? cs.outlineVariant : Colors.transparent,
                  ),
                ),
                child: Text(
                  _categories[i],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: active ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildXpCard(ColorScheme cs) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⚡ 今日训练进度',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Level 3 · 渐入佳境',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6750A4), Color(0xFF9575CD)],
                        ),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.surfaceContainerLow, width: 3),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      size: 14,
                      color: cs.onPrimary,
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '3',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      TextSpan(
                        text: ' / 8 组',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: _openDetail,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: const Text('继续训练 →'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    ColorScheme cs,
    String title,
    String action,
    VoidCallback onAction,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }

  List<Widget> _buildExerciseList(ColorScheme cs) {
    final List<Widget> children = <Widget>[];
    final exercises = _filtered;
    if (exercises.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              '该分类下暂无动作',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
        ),
      );
      return children;
    }
    for (final _Exercise item in exercises) {
      children.add(
        ListTile(
          onTap: _openDetail,
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: cs.primaryContainer,
            child: BodySilhouette(part: item.part),
          ),
          title: Text(
            item.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            item.detail,
            style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
          ),
          trailing: Icon(Icons.play_arrow, color: cs.primary),
        ),
      );
      children.add(
        Divider(
          height: 1,
          thickness: 1,
          indent: 80,
          endIndent: 16,
          color: cs.outlineVariant,
        ),
      );
    }
    return children;
  }
}

class _Exercise {
  const _Exercise(this.name, this.part, this.detail);

  final String name;
  final BodyPart part;
  final String detail;
}
