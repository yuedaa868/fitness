import 'package:flutter/material.dart';

import 'home_page.dart';

/// 个人中心（底部导航 index 3）
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _reminderOn = true;
  bool _useMetric = true;

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('个人中心'),
        actions: [
          IconButton(
            onPressed: () => _showSnack('设置（功能开发中）'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _buildUserCard(cs),
          _buildAchievementCard(cs),
          _sectionTitle(cs, '功能'),
          _buildMenu(cs, <Widget>[
            _menuTile(cs, Icons.fitness_center, '我的动作库', () => _showSnack('我的动作库（功能开发中）')),
            _menuTile(cs, Icons.file_download_outlined, '导入动作', () => _showSnack('导入动作（功能开发中）')),
            _menuTile(cs, Icons.file_upload_outlined, '导出数据', () => _showSnack('导出数据（功能开发中）')),
            _menuTile(cs, Icons.bar_chart, '训练统计', () {
              final shell = context.findAncestorStateOfType<HomePageState>();
              shell?.setState(() => shell.tabIndex = 1);
            }),
            _menuTile(cs, Icons.emoji_events_outlined, '成就徽章', () => _showSnack('成就徽章（功能开发中）')),
          ]),
          _sectionTitle(cs, '设置'),
          _buildMenu(cs, <Widget>[
            _menuTile(cs, Icons.palette_outlined, '主题外观', () => _showSnack('主题外观（功能开发中）'), trailText: '跟随系统'),
            ListTile(
              leading: Icon(Icons.alarm, color: cs.primary),
              title: const Text('训练提醒'),
              trailing: Switch(
                value: _reminderOn,
                onChanged: (bool v) => setState(() => _reminderOn = v),
              ),
            ),
            ListTile(
              leading: Icon(Icons.straighten, color: cs.primary),
              title: const Text('单位设置'),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<bool>(
                  value: _useMetric,
                  items: const [
                    DropdownMenuItem(value: true, child: Text('公制 kg')),
                    DropdownMenuItem(value: false, child: Text('英制 lb')),
                  ],
                  onChanged: (bool? v) {
                    if (v != null) setState(() => _useMetric = v);
                  },
                ),
              ),
            ),
            _menuTile(cs, Icons.info_outline, '关于我们', () => _showSnack('关于我们 v1.0.0'), trailText: 'v1.0.0'),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 8),
            child: Text(
              '健身记录 · v1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(ColorScheme cs) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      elevation: 0,
      color: cs.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: cs.onPrimaryContainer,
              child: Icon(Icons.person, size: 40, color: cs.primaryContainer),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '健身达人',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ID: 10086 · Lv.12',
                    style: TextStyle(fontSize: 14, color: cs.onPrimaryContainer),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '加入于 2025-06-01',
                    style: TextStyle(fontSize: 12, color: cs.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showSnack('编辑资料（功能开发中）'),
              icon: Icon(Icons.edit_outlined, color: cs.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCard(ColorScheme cs) {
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
              '训练成就',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statItem(cs, '128', '训练次数'),
                _statItem(cs, '42', '总动作数'),
                _statItem(cs, '56', '连续天数'),
                _statItem(cs, '12.5t', '总举重量'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(ColorScheme cs, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(ColorScheme cs, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: cs.onSurface,
        ),
      ),
    );
  }

  Widget _buildMenu(ColorScheme cs, List<Widget> tiles) {
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < tiles.length; i++) {
      children.add(tiles[i]);
      if (i != tiles.length - 1) {
        children.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 56,
            color: cs.outlineVariant,
          ),
        );
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(children: children),
      ),
    );
  }

  Widget _menuTile(
    ColorScheme cs,
    IconData icon,
    String title,
    VoidCallback onTap, {
    String? trailText,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: cs.primary),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailText != null)
            Text(
              trailText,
              style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
            ),
          Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}
