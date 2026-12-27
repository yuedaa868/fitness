import 'package:flutter/foundation.dart';

import 'product.dart';

/// 全局购物车状态。
///
/// 选用了 `ChangeNotifier + Provider`：数量、收藏和角标由登录页、购物车页和
/// AppBar 共享，属于跨页面状态，不适合继续用某个页面的 setState 管理。
class CartModel extends ChangeNotifier {
  final Map<String, int> _quantity = <String, int>{};
  final Set<String> _favorites = <String>{};

  int quantityOf(String productId) => _quantity[productId] ?? 0;

  bool isFavorite(String productId) => _favorites.contains(productId);

  int get totalCount => _quantity.values.fold(0, (sum, value) => sum + value);

  int get totalPrice {
    var total = 0;
    for (final product in demoProducts) {
      total += product.price * quantityOf(product.id);
    }
    return total;
  }

  void add(Product product) {
    _quantity[product.id] = quantityOf(product.id) + 1;
    notifyListeners();
  }

  void decrease(Product product) {
    final current = quantityOf(product.id);
    if (current <= 1) {
      _quantity.remove(product.id);
    } else {
      _quantity[product.id] = current - 1;
    }
    notifyListeners();
  }

  /// 长按删除：把该商品数量清零（而不是只减 1）。
  void removeAll(Product product) {
    final removed = _quantity.remove(product.id) != null;
    if (removed) _favorites.remove(product.id);
    notifyListeners();
  }

  /// 双击收藏。
  void toggleFavorite(Product product) {
    if (!_favorites.add(product.id)) {
      _favorites.remove(product.id);
    }
    notifyListeners();
  }

  void seedForDemo() {
    _quantity
      ..clear()
      ..addAll(<String, int>{'p1': 1, 'p3': 1});
    _favorites
      ..clear()
      ..add('p1');
    notifyListeners();
  }

  void clear() {
    _quantity.clear();
    _favorites.clear();
    notifyListeners();
  }
}
