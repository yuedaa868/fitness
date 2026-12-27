import 'package:flutter/material.dart';

/// 商品模型：课堂演示用虚构数据。
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final IconData icon;
}

const List<Product> demoProducts = <Product>[
  Product(
    id: 'p1',
    name: '机械键盘',
    description: '87 键热插拔 · 课堂演示商品',
    price: 299,
    icon: Icons.keyboard_rounded,
  ),
  Product(
    id: 'p2',
    name: '无线鼠标',
    description: '轻量化双模 · 课堂演示商品',
    price: 129,
    icon: Icons.mouse_rounded,
  ),
  Product(
    id: 'p3',
    name: '桌面显示器',
    description: '27 英寸 2K · 课堂演示商品',
    price: 1099,
    icon: Icons.desktop_windows_rounded,
  ),
  Product(
    id: 'p4',
    name: '降噪耳机',
    description: '头戴式蓝牙 · 课堂演示商品',
    price: 499,
    icon: Icons.headphones_rounded,
  ),
];
