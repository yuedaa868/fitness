import 'package:flutter/material.dart';

import '../models/favorite_item.dart';

/// 列表与详情共用的封面组件；Hero 包裹由调用方负责。
class FavoriteCover extends StatelessWidget {
  const FavoriteCover({super.key, required this.item, required this.size});

  final FavoriteItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size > 100 ? 28 : 20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              item.color.withValues(alpha: 0.95),
              item.color.withValues(alpha: 0.65),
            ],
          ),
        ),
        child: Icon(item.icon, color: Colors.white, size: size * 0.46),
      ),
    );
  }
}
