import 'package:flutter/material.dart';

/// 训练统计页（底部导航 index 1）。
///
/// 目前是占位页面：展示 4 个核心统计数字 + 一个周训练量柱状图的草图。
/// 后续可接入 fl_chart / syncfusion_flutter_charts 等库做真图表。
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  static const List<int> _weeklyVolume = [3, 5, 2, 6, 4, 7, 1];
  static const List<String> _weekdayLabels = ['一', '二', '三', '四', '五', '六', '日'];

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('训练统计'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _buildOverviewCard(cs),
          _buildWeeklyChart(cs),
          _buildHint(cs),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(ColorScheme cs) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      elevation: 0,
      color: cs.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '本周概览',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bigNumber(cs, '4', '训练日'),
                _bigNumber(cs, '35', '总组数'),
                _bigNumber(cs, '24', '总动作'),
                _bigNumber(cs, '1.2t', '总重量'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bigNumber(ColorScheme cs, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: cs.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: cs.onPrimaryContainer,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(ColorScheme cs) {
    final int max = _weeklyVolume.reduce((a, b) => a > b ? a : b);
    final double barHeight = 120;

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
              '近 7 天训练量（组数）',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: barHeight + 24,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List<Widget>.generate(_weeklyVolume.length, (i) {
                  final double h = (_weeklyVolume[i] / max) * barHeight;
                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_weeklyVolume[i]}',
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: h,
                          width: 20,
                          decoration: BoxDecoration(
                            color: i == DateTime.now().weekday - 1
                                ? cs.primary
                                : cs.primaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _weekdayLabels[i],
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHint(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          '📊 更丰富的图表（趋势线 / PR 追踪 / 热力图）\n将在后续版本中加入',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
