import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_model.dart';
import '../models/product.dart';
import '../widgets/cart_badge.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  /// 结算勾选状态放在父级：商品卡只负责显示和回调，底部汇总条能直接读取。
  /// 这是本作业“状态提升”改造后的版本；若放回每张商品卡内部，汇总条将拿不到。
  final Set<String> _checkedIds = <String>{};
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final cart = context.read<CartModel>();
    for (final product in demoProducts) {
      if (cart.quantityOf(product.id) > 0) _checkedIds.add(product.id);
    }
  }

  void _add(Product product) {
    context.read<CartModel>().add(product);
    setState(() => _checkedIds.add(product.id));
  }

  void _decrease(Product product) {
    final cart = context.read<CartModel>();
    cart.decrease(product);
    if (cart.quantityOf(product.id) == 0) {
      setState(() => _checkedIds.remove(product.id));
    }
  }

  void _removeAll(Product product) {
    context.read<CartModel>().removeAll(product);
    setState(() => _checkedIds.remove(product.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('长按已删除「${product.name}」')));
  }

  void _toggleFavorite(Product product) {
    context.read<CartModel>().toggleFavorite(product);
    final nowFavorite = context.read<CartModel>().isFavorite(product.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 900),
          content: Text(nowFavorite ? '已收藏「${product.name}」' : '已取消收藏'),
        ),
      );
  }

  void _toggleChecked(Product product, bool? checked) {
    setState(() {
      if (checked ?? false) {
        _checkedIds.add(product.id);
      } else {
        _checkedIds.remove(product.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final studentId =
        ModalRoute.of(context)?.settings.arguments as String? ?? '未记录';
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物车'),
        actions: const <Widget>[CartBadge(), SizedBox(width: 8)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.person_outline_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text('登录学号：$studentId'),
                    const Spacer(),
                    Text(
                      '双击收藏 · 长按删除',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<CartModel>(
                  builder: (context, cart, _) {
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      itemCount: demoProducts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final product = demoProducts[index];
                        return _ProductCard(
                          product: product,
                          quantity: cart.quantityOf(product.id),
                          favorite: cart.isFavorite(product.id),
                          checked: _checkedIds.contains(product.id),
                          onAdd: () => _add(product),
                          onDecrease: () => _decrease(product),
                          onToggleFavorite: () => _toggleFavorite(product),
                          onDelete: () => _removeAll(product),
                          onChecked: (value) => _toggleChecked(product, value),
                        );
                      },
                    );
                  },
                ),
              ),
              _SummaryBar(
                checkedIds: _checkedIds,
                onToggleAll: (checked) {
                  final cart = context.read<CartModel>();
                  setState(() {
                    if (checked ?? false) {
                      _checkedIds.addAll(
                        demoProducts
                            .where((p) => cart.quantityOf(p.id) > 0)
                            .map((p) => p.id),
                      );
                    } else {
                      _checkedIds.clear();
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.favorite,
    required this.checked,
    required this.onAdd,
    required this.onDecrease,
    required this.onToggleFavorite,
    required this.onDelete,
    required this.onChecked,
  });

  final Product product;
  final int quantity;
  final bool favorite;
  final bool checked;
  final VoidCallback onAdd;
  final VoidCallback onDecrease;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;
  final ValueChanged<bool?> onChecked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: favorite ? colors.primary : colors.outlineVariant,
          width: favorite ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: checked,
              onChanged: quantity == 0 ? null : onChecked,
            ),
            // 手势只包“商品信息区”，避免双击/长按识别器与右侧加减按钮抢手势。
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onDoubleTap: onToggleFavorite,
                onLongPress: onDelete,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        product.icon,
                        size: 34,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  product.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                              if (favorite) ...<Widget>[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.star_rounded,
                                  size: 20,
                                  color: Colors.amber.shade700,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '¥ ${product.price}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (quantity == 0)
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: const Text('加入购物车'),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton.outlined(
                    tooltip: '减少',
                    onPressed: onDecrease,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton.filled(
                    tooltip: '增加',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.checkedIds, required this.onToggleAll});

  final Set<String> checkedIds;
  final ValueChanged<bool?> onToggleAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Consumer<CartModel>(
      builder: (context, cart, _) {
        final selectedCount = demoProducts.fold<int>(
          0,
          (sum, product) =>
              sum +
              (checkedIds.contains(product.id)
                  ? cart.quantityOf(product.id)
                  : 0),
        );
        final selectedTotal = demoProducts.fold<int>(
          0,
          (sum, product) =>
              sum +
              (checkedIds.contains(product.id)
                  ? cart.quantityOf(product.id) * product.price
                  : 0),
        );
        final stocked = demoProducts.where((p) => cart.quantityOf(p.id) > 0);
        final allChecked =
            stocked.isNotEmpty &&
            stocked.every((p) => checkedIds.contains(p.id));

        return Material(
          elevation: 8,
          color: colors.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              children: <Widget>[
                Checkbox(
                  value: allChecked,
                  onChanged: stocked.isEmpty ? null : onToggleAll,
                ),
                const Text('全选'),
                const SizedBox(width: 20),
                Text('已选 $selectedCount 件'),
                const Spacer(),
                Text(
                  '合计 ¥ $selectedTotal',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colors.primary),
                ),
                const SizedBox(width: 20),
                FilledButton(
                  onPressed: selectedCount == 0
                      ? null
                      : () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  '已选择 $selectedCount 件，合计 ¥ $selectedTotal（演示结算）',
                                ),
                              ),
                            );
                        },
                  child: const Text('结算'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
