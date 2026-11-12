import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/body_silhouette.dart';
import 'home_page.dart';

/// 详情页：巨型圆形训练环 + 休息倒计时
///
/// 这里是 StatefulWidget，用最基础的 setState 管理三个局部状态：
///   _doneSets      已完成组数
///   _showRest      是否显示休息浮层
///   _restSeconds   剩余秒数
class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const int _totalSets = 5;
  int _doneSets = 3;

  bool _showRest = false;
  int _restSeconds = 78;
  static const int _restTotal = 90;

  Timer? _timer;

  bool get _isFinished => _doneSets >= _totalSets;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _completeSet() {
    if (_isFinished) return;
    setState(() {
      _doneSets++;
      if (_isFinished) {
        _showRest = false;
        _restSeconds = 0;
      } else {
        _restSeconds = _restTotal;
        _showRest = true;
      }
    });
    if (_isFinished) {
      _timer?.cancel();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 全部完成！太棒了！'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() {
        if (_restSeconds > 0) {
          _restSeconds--;
        } else {
          t.cancel();
          _showRest = false;
        }
      });
    });
  }

  void _adjustRest(int delta) {
    setState(() {
      _restSeconds = (_restSeconds + delta).clamp(0, 300);
    });
  }

  void _closeRest() {
    _timer?.cancel();
    setState(() => _showRest = false);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(_isFinished ? '卧推 · 训练完成 ✅' : '卧推 · 第 ${_doneSets + 1} 组'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('更多选项（功能开发中）')),
              );
            },
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _buildExerciseCard(cs),
              _buildRing(cs),
              _buildWeightRepCards(cs),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  _isFinished
                      ? '🏆 历史最佳: 80kg × 12次 · 本次追平重量 PR'
                      : '🏆 历史最佳: 80kg × 12次 · 本次追平重量 PR',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ),
              _buildCompleteButton(),
              if (_isFinished) _buildBackToHome(cs),
            ],
          ),
          if (_showRest && !_isFinished) _buildRestOverlay(cs),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(ColorScheme cs) {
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
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: cs.primaryContainer,
              child: const BodySilhouette(part: BodyPart.chest, size: 36),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '卧推 Bench Press',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '胸部 · 推类动作',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRing(ColorScheme cs) {
    final double progress = _doneSets / _totalSets;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surfaceContainerHigh, width: 16),
                ),
              ),
              SizedBox(
                width: 230,
                height: 230,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 16,
                  color: cs.primary,
                  backgroundColor: Colors.transparent,
                ),
              ),
              _tick(left: 133, top: 26, done: true, cs: cs),
              _tick(left: 235, top: 100, done: true, cs: cs),
              _tick(left: 196, top: 220, done: _doneSets > 2, cs: cs),
              _tick(left: 72, top: 222, done: _doneSets > 3, cs: cs, small: true),
              _tick(left: 33, top: 102, done: _doneSets > 4, cs: cs, small: true),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isFinished ? '训练完成' : '正在进行',
                    style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$_doneSets',
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          color: cs.primary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '/$_totalSets',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isFinished ? '全部 5 组 ✓' : '第 $_doneSets 组',
                    style: TextStyle(fontSize: 18, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 30,
                      color: Color(0xFFD4AF37),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFD4AF37),
                            Color(0xFFF5E663),
                            Color(0xFFD4AF37),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '新 PR!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: Color(0xFF5D4E00),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tick({
    required double left,
    required double top,
    required bool done,
    required ColorScheme cs,
    bool small = false,
  }) {
    final double d = done ? 14 : 10;
    return Positioned(
      left: left + (small ? 2 : 0),
      top: top + (small ? 2 : 0),
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          color: done ? cs.primary : cs.outlineVariant,
          shape: BoxShape.circle,
          boxShadow: done
              ? [
                  BoxShadow(
                    color: cs.surfaceContainerLow,
                    spreadRadius: 3,
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _buildWeightRepCards(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(child: _statCard(cs, '重量', '80', 'kg')),
          const SizedBox(width: 12),
          Expanded(child: _statCard(cs, '次数', '6', '次')),
        ],
      ),
    );
  }

  Widget _statCard(ColorScheme cs, String label, String value, String unit) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.5,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: cs.onSurface,
                  ),
                ),
                TextSpan(
                  text: unit,
                  style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: SizedBox(
          width: 200,
          height: 200,
          child: FilledButton(
            onPressed: _isFinished ? null : _completeSet,
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_isFinished ? Icons.check_circle : Icons.check, size: 32),
                const SizedBox(height: 4),
                Text(
                  _isFinished ? '已完成' : '完成本组',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackToHome(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 32),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: () {
            // Shell 的 index 0 是首页
            final shell = context.findAncestorStateOfType<HomePageState>();
            shell?.setState(() => shell.tabIndex = 0);
          },
          icon: const Icon(Icons.home),
          label: const Text('回到首页，开始下一组训练 →'),
        ),
      ),
    );
  }

  Widget _buildRestOverlay(ColorScheme cs) {
    final double restProgress = _restSeconds / _restTotal;

    return Positioned.fill(
      child: Container(
        color: Colors.black45,
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 120, left: 16, right: 16),
        child: Container(
          width: 311,
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          decoration: BoxDecoration(
            color: cs.surfaceContainer,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '⏱ 休息倒计时',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: CircularProgressIndicator(
                        value: restProgress,
                        strokeWidth: 10,
                        color: cs.primary,
                        backgroundColor: cs.surfaceContainerHigh,
                      ),
                    ),
                    Text(
                      '${_restSeconds}s',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => _adjustRest(-15),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(72, 44),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('−15s'),
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton(
                    onPressed: () => _adjustRest(15),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(72, 44),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('+15s'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _closeRest,
                child: const Text('跳过休息 →'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
