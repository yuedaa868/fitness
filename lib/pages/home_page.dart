import 'package:flutter/material.dart';

import '../models/body_part.dart';
import '../models/exercise_config.dart';
import '../services/preferences_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/body_silhouette.dart';
import 'detail_page.dart';
import 'profile_page.dart';
import 'stats_page.dart';

/// Shell 容器：用 IndexedStack 承载底部 3 个 tab。
///
/// 训练详情不再作为 tab，而是用 Navigator.push 打开，
/// 这样每个动作都能带上自己的 [ExerciseConfig]。
/// 动作列表数据统一由这里持有，子页面通过回调修改。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int tabIndex = 0;

  List<ExerciseConfig> _exercises = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final list = await PreferencesService.instance.loadExercises();
    if (!mounted) return;
    setState(() {
      _exercises = list;
      _loading = false;
    });
  }

  /// 打开训练详情；返回后重新读盘，保证列表副标题同步
  Future<void> _openDetail(ExerciseConfig config) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => DetailPage(config: config)),
    );
    await _reload();
  }

  Future<void> _deleteExercise(ExerciseConfig config) async {
    // Dismissible 要求条目在 onDismissed 后立刻从树上消失，
    // 因此先同步移除本地状态，再异步写盘
    setState(() {
      _exercises =
          _exercises.where((e) => e.id != config.id).toList(growable: false);
    });
    final list = await PreferencesService.instance.removeExercise(config.id);
    if (!mounted) return;
    setState(() => _exercises = list);
  }

  /// 新增动作
  Future<void> _addExercise() async {
    final created = await showDialog<ExerciseConfig>(
      context: context,
      builder: (_) => const _AddExerciseDialog(),
    );
    if (created == null) return;
    await PreferencesService.instance.addExercise(created);
    await _reload();
  }

  /// 中间的圆按钮：选一个动作开始训练
  Future<void> _pickAndStart() async {
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('还没有动作，先点右上角 + 添加一个吧')),
      );
      return;
    }

    final picked = await showModalBottomSheet<ExerciseConfig>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Text(
                      '选择要训练的动作',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _exercises.length,
                  itemBuilder: (_, i) {
                    final e = _exercises[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: cs.primaryContainer,
                        child: BodySilhouette(part: e.bodyPart, size: 28),
                      ),
                      title: Text(e.name),
                      subtitle: Text(e.subtitle),
                      onTap: () => Navigator.pop(ctx, e),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (picked != null && mounted) {
      await _openDetail(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: [
          HomeFeedPage(
            exercises: _exercises,
            loading: _loading,
            onOpen: _openDetail,
            onAdd: _addExercise,
            onDelete: _deleteExercise,
          ),
          const StatsPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: tabIndex,
        onTap: (index) => setState(() => tabIndex = index),
        onAddTap: _pickAndStart,
      ),
    );
  }
}

// ============================================================================
// 首页 Feed（Shell 的 index 0）
// ============================================================================

class HomeFeedPage extends StatefulWidget {
  const HomeFeedPage({
    super.key,
    required this.exercises,
    required this.loading,
    required this.onOpen,
    required this.onAdd,
    required this.onDelete,
  });

  final List<ExerciseConfig> exercises;
  final bool loading;
  final ValueChanged<ExerciseConfig> onOpen;
  final VoidCallback onAdd;
  final ValueChanged<ExerciseConfig> onDelete;

  @override
  State<HomeFeedPage> createState() => _HomeFeedPageState();
}

class _HomeFeedPageState extends State<HomeFeedPage> {
  int _categoryIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<String> _categories = ['全部', '胸部', '背部', '腿部', '肩部', '手臂'];

  /// 分类下标 → 部位。分类 chip 由 BodyPartX.all 生成，避免手工映射出错
  BodyPart? get _selectedPart {
    if (_categoryIndex == 0) return null;
    final i = _categoryIndex - 1;
    if (i < 0 || i >= BodyPartX.all.length) return null;
    return BodyPartX.all[i];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExerciseConfig> get _filtered {
    Iterable<ExerciseConfig> list = widget.exercises;

    final part = _selectedPart;
    if (part != null) {
      list = list.where((e) => e.bodyPart == part);
    }

    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((e) => e.name.toLowerCase().contains(q));
    }

    return list.toList();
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
            onPressed: widget.onAdd,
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
          _buildTodayCard(cs),
          _buildSectionHeader(cs),
          ..._buildExerciseList(cs),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 搜索
  // ---------------------------------------------------------------------------

  Widget _buildSearchBar(ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 22, color: cs.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: '搜索动作...',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
              icon: const Icon(Icons.close, size: 20),
              tooltip: '清空',
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 分类
  // ---------------------------------------------------------------------------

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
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
                    color:
                        active ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 今日概览卡片
  // ---------------------------------------------------------------------------

  Widget _buildTodayCard(ColorScheme cs) {
    final int totalSets =
        widget.exercises.fold(0, (sum, e) => sum + e.targetSets);
    final int totalVolume = widget.exercises.fold(
      0,
      (sum, e) => sum + (e.weightKg * e.reps * e.targetSets).round(),
    );

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
              '⚡ 动作库概览',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _overviewItem(cs, '${widget.exercises.length}', '个动作'),
                _overviewItem(cs, '$totalSets', '目标组数'),
                _overviewItem(cs, '${(totalVolume / 1000).toStringAsFixed(1)}t', '总容量'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewItem(ColorScheme cs, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '我的动作',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
          TextButton.icon(
            onPressed: widget.onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('新增动作'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 动作列表
  // ---------------------------------------------------------------------------

  List<Widget> _buildExerciseList(ColorScheme cs) {
    if (widget.loading) {
      return const [
        Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    final exercises = _filtered;

    if (exercises.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 24),
          child: Column(
            children: [
              Icon(
                Icons.fitness_center,
                size: 48,
                color: cs.onSurfaceVariant.withAlpha(120),
              ),
              const SizedBox(height: 12),
              Text(
                widget.exercises.isEmpty ? '还没有动作，先添加一个吧' : '没有匹配的动作',
                style: TextStyle(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('新增动作'),
              ),
            ],
          ),
        ),
      ];
    }

    final List<Widget> children = <Widget>[];
    for (final ExerciseConfig item in exercises) {
      children.add(
        Dismissible(
          key: ValueKey<String>(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: cs.errorContainer,
            child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
          ),
          confirmDismiss: (_) async {
            return await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('删除动作'),
                    content: Text('确定要删除「${item.name}」吗？'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('删除'),
                      ),
                    ],
                  ),
                ) ??
                false;
          },
          onDismissed: (_) => widget.onDelete(item),
          child: ListTile(
            onTap: () => widget.onOpen(item),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: cs.primaryContainer,
              child: BodySilhouette(part: item.bodyPart, size: 32),
            ),
            title: Text(
              item.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              '${item.bodyPart.label} · ${item.subtitle}',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
            trailing: Icon(Icons.play_arrow, color: cs.primary),
          ),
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

// ============================================================================
// 新增动作弹窗
// ============================================================================

class _AddExerciseDialog extends StatefulWidget {
  const _AddExerciseDialog();

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  final TextEditingController _nameController = TextEditingController();
  BodyPart _part = BodyPart.chest;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('新增动作'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: '动作名称',
              hintText: '例如：平板支撑',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<BodyPart>(
            initialValue: _part,
            decoration: const InputDecoration(
              labelText: '训练部位',
              border: OutlineInputBorder(),
            ),
            items: BodyPartX.all
                .map(
                  (p) => DropdownMenuItem<BodyPart>(
                    value: p,
                    child: Text(p.label),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _part = v);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              ExerciseConfig(
                id: ExerciseConfig.generateId(),
                name: name,
                bodyPart: _part,
              ),
            );
          },
          child: const Text('添加'),
        ),
      ],
    );
  }
}
