import 'package:flutter/material.dart';

/// 底部导航栏：中间「＋」凸起成一个圆形大按钮。
///
/// 结构说明（纯布局组件，没有用任何高级 API）：
///   SizedBox(高 104)
///     └ Stack
///         ├ Positioned  导航条本体（高 80，底部对齐）
///         └ Positioned  中间凸起的圆按钮（向上偏移 42，盖住导航条上沿）
///
/// 训练详情页不再作为 tab，而是通过中间的圆按钮 / 动作列表
/// 用 Navigator.push 打开，这样每个动作都能带上自己的配置参数。
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  /// 当前选中的项：0 首页 / 1 统计 / 2 我的
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// 中间凸起按钮：开始训练（选择动作）
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 104,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ---------- 导航条本体 ----------
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  _buildItem(cs, 0, Icons.home_outlined, Icons.home, '首页'),
                  _buildItem(cs, 1, Icons.bar_chart_outlined, Icons.bar_chart, '统计'),
                  // 给中间的凸起按钮留出空位（72 = 56 按钮 + 两侧空隙）
                  const SizedBox(width: 72),
                  _buildItem(cs, 2, Icons.person_outline, Icons.person, '我的'),
                ],
              ),
            ),
          ),

          // ---------- 中间凸起的大圆按钮 ----------
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Center(
              child: GestureDetector(
                onTap: onAddTap,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    // 4px 表面色描边：让圆按钮和导航条“分开”，制造凸起感
                    border: Border.all(color: cs.surface, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(Icons.play_arrow, color: cs.onPrimary, size: 30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 单个导航项：图标 + 文字，选中时图标套一个 secondaryContainer 胶囊底
  Widget _buildItem(
    ColorScheme cs,
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final bool active = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: active ? cs.secondaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Icon(
                active ? activeIcon : icon,
                size: 22,
                color: active ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: active ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
