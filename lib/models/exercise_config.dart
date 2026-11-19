import 'dart:math';

import 'body_part.dart';

/// 动作配置 — 每个训练动作的完整配置。
///
/// 这是 immutable 类，修改时用 [copyWith] 返回新实例，
/// 方便后续存入 shared_preferences 时做 diff。
class ExerciseConfig {
  const ExerciseConfig({
    required this.id,
    required this.name,
    required this.bodyPart,
    this.targetSets = 5,
    this.weightKg = 80,
    this.reps = 10,
    this.restSeconds = 90,
  });

  /// 唯一 ID（用时间戳生成，足够简单）
  final String id;

  /// 动作中文名，如"卧推"
  final String name;

  /// 所属部位
  final BodyPart bodyPart;

  /// 目标组数（默认 5）
  final int targetSets;

  /// 重量 kg（默认 80）
  final double weightKg;

  /// 每次次数（默认 10）
  final int reps;

  /// 组间休息秒数（默认 90）
  final int restSeconds;

  // ---------------------------------------------------------------------------
  // 序列化
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bodyPartIndex': bodyPart.index,
        'targetSets': targetSets,
        'weightKg': weightKg,
        'reps': reps,
        'restSeconds': restSeconds,
      };

  factory ExerciseConfig.fromJson(Map<String, dynamic> json) {
    final rawWeight = (json['weightKg'] as num?)?.toDouble() ?? 80;
    final rawName = (json['name'] as String?)?.trim() ?? '';
    final rawId = (json['id'] as String?)?.trim() ?? '';

    return ExerciseConfig(
      id: rawId.isEmpty ? _newId() : rawId,
      name: rawName.isEmpty ? '未命名动作' : rawName,
      bodyPart: BodyPartX.fromIndex((json['bodyPartIndex'] as num?)?.toInt() ?? 0),
      // 反序列化时做范围钳制，避免脏数据让圆环 initialValue 断言崩溃
      targetSets: ((json['targetSets'] as num?)?.toInt() ?? 5).clamp(1, 20),
      weightKg: rawWeight.isFinite ? rawWeight.clamp(0, 1000) : 80,
      reps: ((json['reps'] as num?)?.toInt() ?? 10).clamp(1, 100),
      restSeconds: ((json['restSeconds'] as num?)?.toInt() ?? 90).clamp(0, 600),
    );
  }

  /// 生成唯一 id：时间戳 + 随机后缀，避免同一毫秒内撞 id
  static String _newId() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = Random().nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
    return 'ex_${ts}_$rand';
  }

  /// 供新增动作时生成 id
  static String generateId() => _newId();

  // ---------------------------------------------------------------------------
  // Immutable 更新
  // ---------------------------------------------------------------------------

  ExerciseConfig copyWith({
    String? id,
    String? name,
    BodyPart? bodyPart,
    int? targetSets,
    double? weightKg,
    int? reps,
    int? restSeconds,
  }) =>
      ExerciseConfig(
        id: id ?? this.id,
        name: name ?? this.name,
        bodyPart: bodyPart ?? this.bodyPart,
        targetSets: targetSets ?? this.targetSets,
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        restSeconds: restSeconds ?? this.restSeconds,
      );

  // ---------------------------------------------------------------------------
  // 默认数据（首次启动写入 shared_preferences）
  // ---------------------------------------------------------------------------

  static List<ExerciseConfig> get defaults {
    final String ts = DateTime.now().microsecondsSinceEpoch.toString();
    return [
      ExerciseConfig(
        id: 'default_${ts}_1',
        name: '卧推 Bench Press',
        bodyPart: BodyPart.chest,
        targetSets: 5,
        weightKg: 80,
        reps: 6,
        restSeconds: 120,
      ),
      ExerciseConfig(
        id: 'default_${ts}_2',
        name: '深蹲 Squat',
        bodyPart: BodyPart.legs,
        targetSets: 4,
        weightKg: 100,
        reps: 8,
        restSeconds: 150,
      ),
      ExerciseConfig(
        id: 'default_${ts}_3',
        name: '硬拉 Deadlift',
        bodyPart: BodyPart.back,
        targetSets: 5,
        weightKg: 120,
        reps: 5,
        restSeconds: 180,
      ),
      ExerciseConfig(
        id: 'default_${ts}_4',
        name: '引体向上 Pull-up',
        bodyPart: BodyPart.arms,
        targetSets: 3,
        weightKg: 0,
        reps: 8,
        restSeconds: 90,
      ),
      ExerciseConfig(
        id: 'default_${ts}_5',
        name: '哑铃肩推 OHP',
        bodyPart: BodyPart.shoulders,
        targetSets: 3,
        weightKg: 16,
        reps: 12,
        restSeconds: 90,
      ),
    ];
  }

  /// 简短描述，用于列表副标题
  String get subtitle => '$targetSets组 × $reps次 · ${weightKg.toInt()} kg';

  @override
  String toString() => 'ExerciseConfig($name, ${bodyPart.label}, $targetSets×$reps, ${weightKg}kg)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseConfig &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
