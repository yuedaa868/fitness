import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gradient_circular_slider/gradient_circular_slider.dart';

import '../models/body_part.dart';
import '../models/exercise_config.dart';
import '../services/preferences_service.dart';
import '../widgets/body_silhouette.dart';

/// 训练详情页：可拖动的圆环 + 可编辑的重量/次数/休息 + 休息倒计时。
///
/// 每个动作都通过 [config] 传入自己的配置，页面不再写死"卧推"。
/// 任何修改都会立刻写回 shared_preferences，返回列表后副标题同步更新。
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.config});

  final ExerciseConfig config;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late ExerciseConfig _config;

  /// 已完成组数（每次进入详情从头开始）
  int _doneSets = 0;

  bool _showRest = false;
  int _restSeconds = 0;

  /// 本轮休息的起始秒数，作为进度条分母（用户中途 ±15s 不会让进度失真）
  int _restStartSeconds = 1;

  Timer? _timer;
  Timer? _persistDebounce;

  /// 圆环是否有尚未落盘的修改（用于退出前补写）
  bool _dirty = false;

  int get _totalSets => _config.targetSets;
  bool get _isFinished => _doneSets >= _totalSets;

  @override
  void initState() {
    super.initState();
    _config = widget.config;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _persistDebounce?.cancel();
    // 防抖还没触发就退出详情时，补一次落盘，避免最后一次拖动丢失
    if (_dirty) {
      // 页面已销毁，无需等待结果；ignore() 避免持久化异常变成未处理异步错误
      PreferencesService.instance.updateExercise(_config).ignore();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // 持久化
  // ---------------------------------------------------------------------------

  Future<void> _persist() async {
    _dirty = false;
    await PreferencesService.instance.updateExercise(_config);
  }

  /// 圆环的「点击中心直接输入数值」只会触发 onChanged，不会触发 onChangeEnd，
  /// 所以这里用防抖落盘：拖动时不会每帧写盘，点击输入也能持久化。
  void _schedulePersist() {
    _dirty = true;
    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 400), _persist);
  }

  void _flushPersist() {
    _persistDebounce?.cancel();
    _persist();
  }

  void _apply(ExerciseConfig next) {
    setState(() {
      _config = next;
      if (_doneSets > _config.targetSets) {
        _doneSets = _config.targetSets;
      }
    });
    _persist();
  }

  // ---------------------------------------------------------------------------
  // 完成一组 + 休息倒计时
  // ---------------------------------------------------------------------------

  void _completeSet() {
    if (_isFinished) return;
    setState(() {
      _doneSets++;
      if (_isFinished) {
        _restSeconds = 0;
        _showRest = false;
      } else {
        _restSeconds = _config.restSeconds;
        _restStartSeconds = _config.restSeconds == 0 ? 1 : _config.restSeconds;
        _showRest = true;
      }
    });
    _timer?.cancel();

    if (_isFinished) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 全部完成！太棒了！'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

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
      _restSeconds = (_restSeconds + delta).clamp(0, 600);
    });
  }

  void _closeRest() {
    _timer?.cancel();
    setState(() => _showRest = false);
  }

  void _resetSession() {
    _timer?.cancel();
    setState(() {
      _doneSets = 0;
      _showRest = false;
      _restSeconds = 0;
    });
  }

  // ---------------------------------------------------------------------------
  // 编辑弹窗
  // ---------------------------------------------------------------------------

  /// 数字输入弹窗：只允许数字/小数点，越界或非法时在输入框内提示错误
  Future<void> _editNumber({
    required String title,
    required String unit,
    required double initial,
    required bool decimal,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
  }) async {
    final controller = TextEditingController(
      text: decimal ? initial.toStringAsFixed(1) : initial.toInt().toString(),
    );
    String? errorText;

    final double? result = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('修改$title'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
              ),
            ],
            decoration: InputDecoration(
              labelText: title,
              suffixText: unit,
              errorText: errorText,
              helperText: '范围 ${min.toInt()}–${max.toInt()}',
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final raw = controller.text.trim();
                final value = double.tryParse(raw);

                if (value == null || !value.isFinite) {
                  setDialogState(() => errorText = '请输入数字');
                  return;
                }
                if (value < min || value > max) {
                  setDialogState(
                    () => errorText = '范围 ${min.toInt()}–${max.toInt()}',
                  );
                  return;
                }
                Navigator.pop(ctx, value);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    // 弹窗关闭后再回到本页，可能已在返回途中
    if (!mounted) return;
    if (result != null) onSaved(result);
  }

  void _editWeight() {
    _editNumber(
      title: '重量',
      unit: 'kg',
      initial: _config.weightKg,
      decimal: true,
      min: 0,
      max: 1000,
      onSaved: (v) => _apply(_config.copyWith(weightKg: v)),
    );
  }

  void _editReps() {
    _editNumber(
      title: '次数',
      unit: '次',
      initial: _config.reps.toDouble(),
      decimal: false,
      min: 1,
      max: 100,
      onSaved: (v) => _apply(_config.copyWith(reps: v.toInt())),
    );
  }

  void _editRest() {
    _editNumber(
      title: '休息时长',
      unit: '秒',
      initial: _config.restSeconds.toDouble(),
      decimal: false,
      min: 0,
      max: 600,
      onSaved: (v) => _apply(_config.copyWith(restSeconds: v.toInt())),
    );
  }

  void _editName() {
    final controller = TextEditingController(text: _config.name);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改动作名称'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '名称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              _apply(_config.copyWith(name: name));
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _isFinished ? '${_config.name} · 训练完成 ✅' : _config.name,
        ),
        actions: [
          IconButton(
            onPressed: _editName,
            icon: const Icon(Icons.edit_outlined),
            tooltip: '修改名称',
          ),
          IconButton(
            onPressed: _resetSession,
            icon: const Icon(Icons.restart_alt),
            tooltip: '重置本次训练',
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _buildExerciseCard(cs),
              _buildRingCard(cs),
              _buildStatCards(cs),
              _buildRestCard(cs),
              const SizedBox(height: 8),
              _buildCompleteButton(),
              if (_isFinished) _buildBackButton(cs),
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
              child: BodySilhouette(part: _config.bodyPart, size: 36),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _config.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_config.bodyPart.label} · ${_config.bodyPart.englishLabel}',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _editName,
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  /// 圆环卡片：拖动节点改目标组数
  Widget _buildRingCard(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                GradientCircularSlider(
                  minValue: 1,
                  maxValue: 20,
                  initialValue: _totalSets.toDouble(),
                  shouldClampToInteger: true,
                  decimalPrecision: 0,
                  prefix: '',
                  ringThickness: 16,
                  knobRadius: 15,
                  knobColor: cs.primary,
                  gradientColors: [cs.primary, cs.tertiary],
                  ringBackgroundColor: cs.surfaceContainerHigh,
                  enableHaptics: true,
                  labelText: '组',
                  labelStyle: TextStyle(
                    fontSize: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  onChanged: (value) {
                    // 拖动 / 中心输入过程中只更新内存，用防抖落盘
                    final next = value.round().clamp(1, 20);
                    if (next == _config.targetSets) return;
                    setState(() {
                      _config = _config.copyWith(targetSets: next);
                      if (_doneSets > next) _doneSets = next;
                    });
                    _schedulePersist();
                  },
                  onChangeEnd: _flushPersist,
                ),
                // 圆环中心下方的完成进度（圆环本来就是透明中心，避免遮挡）
                Positioned(
                  bottom: 44,
                  child: Text(
                    '已完成 $_doneSets / $_totalSets 组',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: _isFinished ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '拖动圆环节点可调整目标组数（1–20）',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              cs,
              label: '重量',
              value: _config.weightKg.toStringAsFixed(
                _config.weightKg % 1 == 0 ? 0 : 1,
              ),
              unit: 'kg',
              onTap: _editWeight,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              cs,
              label: '次数',
              value: '${_config.reps}',
              unit: '次',
              onTap: _editReps,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              cs,
              label: '组间休息',
              value: '${_config.restSeconds}',
              unit: '秒',
              onTap: _editRest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    ColorScheme cs, {
    required String label,
    required String value,
    required String unit,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cs.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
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
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: cs.onSurface,
                      ),
                    ),
                    TextSpan(
                      text: unit,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '点击修改',
                style: TextStyle(fontSize: 10, color: cs.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRestCard(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            '组间休息 ${_config.restSeconds} 秒',
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => _apply(
              _config.copyWith(
                restSeconds: (_config.restSeconds - 15).clamp(0, 600),
              ),
            ),
            child: const Text('−15s'),
          ),
          TextButton(
            onPressed: () => _apply(
              _config.copyWith(
                restSeconds: (_config.restSeconds + 15).clamp(0, 600),
              ),
            ),
            child: const Text('+15s'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SizedBox(
          width: 180,
          height: 180,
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
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_doneSets / $_totalSets',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          label: const Text('返回动作列表'),
        ),
      ),
    );
  }

  Widget _buildRestOverlay(ColorScheme cs) {
    final double restProgress =
        (_restSeconds / _restStartSeconds).clamp(0.0, 1.0);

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
