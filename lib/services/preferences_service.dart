import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/exercise_config.dart';

/// 本地持久化服务 — 用 shared_preferences 存动作列表。
///
/// 设计要点：
/// - 单例，避免多处重复构造；
/// - 整个动作列表序列化成一个 JSON 字符串存一个 key，数据量很小；
/// - 只有「从未写过」才写入内置默认动作；空数组是合法状态（用户删光了），不得复活默认值；
/// - 所有写操作串行排队，避免并发读改写互相覆盖。
class PreferencesService {
  PreferencesService._();

  static final PreferencesService instance = PreferencesService._();

  static const String _key = 'fitness.exercises.v1';

  /// 写操作串行队列。
  ///
  /// [_pending] 统计「已入队但尚未完成」的任务数（含正在执行的那个），
  /// 只有它为 0 时才允许重置链——否则新任务会与尚未完成的写入并行，造成读改写覆盖。
  /// 队列为空时重置链，可以避免异常/中断留下的未完成 future 永久卡住后续调用。
  Future<void> _tail = Future<void>.value();
  int _pending = 0;

  Future<T> _enqueue<T>(Future<T> Function() action) {
    if (_pending == 0) {
      _tail = Future<void>.value();
    }
    _pending++;

    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, s) {
        completer.completeError(e, s);
      } finally {
        _pending--;
        if (_pending == 0) {
          _tail = Future<void>.value();
        }
      }
    });
    return completer.future;
  }

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  // ---------------------------------------------------------------------------
  // 内部读写（不排队，只在队列内部调用）
  // ---------------------------------------------------------------------------

  Future<List<ExerciseConfig>> _read() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_key);

    // 从未写过 → 首次启动，写入默认动作
    if (raw == null) {
      final defaults = ExerciseConfig.defaults;
      await _write(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('本地数据不是数组');
      }
      final list = decoded
          .whereType<Map<String, dynamic>>()
          .map(ExerciseConfig.fromJson)
          .toList();
      final deduped = _dedupeIds(list);
      // 去重/钳制修正过的数据要回写，否则每次启动都会重新生成
      if (!_sameIds(deduped, list)) {
        await _write(deduped);
      }
      return deduped;
    } catch (_) {
      // 数据损坏 → 回退默认值，避免启动崩溃
      final defaults = ExerciseConfig.defaults;
      await _write(defaults);
      return defaults;
    }
  }

  Future<void> _write(List<ExerciseConfig> list) async {
    final prefs = await _prefs();
    final raw = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  bool _sameIds(List<ExerciseConfig> a, List<ExerciseConfig> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  /// 历史脏数据可能有重复 id，重复会导致 Dismissible 重复 key 与更新错行
  List<ExerciseConfig> _dedupeIds(List<ExerciseConfig> list) {
    final seen = <String>{};
    final result = <ExerciseConfig>[];
    for (final e in list) {
      if (seen.add(e.id)) {
        result.add(e);
      } else {
        final fixed = e.copyWith(id: ExerciseConfig.generateId());
        seen.add(fixed.id);
        result.add(fixed);
      }
    }
    return result;
  }

  Future<List<ExerciseConfig>> _mutate(
    void Function(List<ExerciseConfig> list) change,
  ) {
    return _enqueue(() async {
      final list = await _read();
      change(list);
      await _write(list);
      return list;
    });
  }

  // ---------------------------------------------------------------------------
  // 公开 API
  // ---------------------------------------------------------------------------

  /// 读取动作列表；只有从未写过本地数据时才写入默认值
  Future<List<ExerciseConfig>> loadExercises() => _enqueue(_read);

  /// 覆盖保存整个列表
  Future<void> saveExercises(List<ExerciseConfig> list) => _mutate((target) {
        target
          ..clear()
          ..addAll(list);
      });

  Future<List<ExerciseConfig>> addExercise(ExerciseConfig config) =>
      _mutate((list) => list.add(config));

  Future<List<ExerciseConfig>> removeExercise(String id) =>
      _mutate((list) => list.removeWhere((e) => e.id == id));

  /// 按 id 更新；不存在时追加
  Future<List<ExerciseConfig>> updateExercise(ExerciseConfig config) =>
      _mutate((list) {
        final index = list.indexWhere((e) => e.id == config.id);
        if (index >= 0) {
          list[index] = config;
        } else {
          list.add(config);
        }
      });
}
