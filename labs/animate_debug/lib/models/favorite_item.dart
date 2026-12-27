import 'package:flutter/material.dart';

/// 收藏项：课堂演示用虚构数据。
class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
  final Color color;
}

const List<FavoriteItem> demoItems = <FavoriteItem>[
  FavoriteItem(
    id: 'f1',
    title: '深海呼吸',
    subtitle: '3 分钟晨间放松 · 演示数据',
    tag: '冥想',
    icon: Icons.waves_rounded,
    color: Color(0xFF1F6F8B),
  ),
  FavoriteItem(
    id: 'f2',
    title: '晨间拉伸',
    subtitle: '8 个动作 · 演示数据',
    tag: '运动',
    icon: Icons.self_improvement_rounded,
    color: Color(0xFF6A8E3A),
  ),
  FavoriteItem(
    id: 'f3',
    title: '白噪音',
    subtitle: '雨声 / 海浪 / 森林 · 演示数据',
    tag: '声音',
    icon: Icons.graphic_eq_rounded,
    color: Color(0xFF7B5EA7),
  ),
  FavoriteItem(
    id: 'f4',
    title: '番茄专注',
    subtitle: '25 分钟一个循环 · 演示数据',
    tag: '专注',
    icon: Icons.timer_outlined,
    color: Color(0xFFC65D2E),
  ),
  FavoriteItem(
    id: 'f5',
    title: '睡前阅读',
    subtitle: '今晚读 10 页 · 演示数据',
    tag: '阅读',
    icon: Icons.menu_book_rounded,
    color: Color(0xFF2F6690),
  ),
  FavoriteItem(
    id: 'f6',
    title: '饮水提醒',
    subtitle: '每 60 分钟一次 · 演示数据',
    tag: '习惯',
    icon: Icons.water_drop_outlined,
    color: Color(0xFF2A9D8F),
  ),
];
