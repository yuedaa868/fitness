import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitness_app/models/body_part.dart';
import 'package:fitness_app/models/exercise_config.dart';
import 'package:fitness_app/services/preferences_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('首次读取返回默认动作并写入本地', () async {
    final list = await PreferencesService.instance.loadExercises();

    expect(list.length, 5);
    expect(list.first.name, contains('卧推'));
  });

  test('save / load 往返数据一致', () async {
    final service = PreferencesService.instance;
    final original = <ExerciseConfig>[
      const ExerciseConfig(
        id: 'a1',
        name: '测试A',
        bodyPart: BodyPart.back,
        targetSets: 7,
        weightKg: 55.5,
        reps: 9,
        restSeconds: 60,
      ),
      const ExerciseConfig(
        id: 'a2',
        name: '测试B',
        bodyPart: BodyPart.arms,
        targetSets: 2,
        weightKg: 10,
        reps: 20,
        restSeconds: 45,
      ),
    ];

    await service.saveExercises(original);
    final restored = await service.loadExercises();

    expect(restored.length, original.length);
    for (int i = 0; i < original.length; i++) {
      expect(restored[i].toJson(), original[i].toJson());
    }
  });

  test('add / remove / update 生效', () async {
    final service = PreferencesService.instance;
    await service.saveExercises(<ExerciseConfig>[]);

    const cfg = ExerciseConfig(id: 'x1', name: '平板支撑', bodyPart: BodyPart.chest);
    final afterAdd = await service.addExercise(cfg);
    expect(afterAdd.any((e) => e.id == 'x1'), isTrue);

    final afterUpdate = await service.updateExercise(cfg.copyWith(targetSets: 12));
    final updated = afterUpdate.firstWhere((e) => e.id == 'x1');
    expect(updated.targetSets, 12);

    final afterRemove = await service.removeExercise('x1');
    expect(afterRemove.any((e) => e.id == 'x1'), isFalse);
  });

  test('删光所有动作后不会复活默认值', () async {
    final service = PreferencesService.instance;
    final defaults = await service.loadExercises();
    expect(defaults, isNotEmpty);

    for (final e in List<ExerciseConfig>.from(defaults)) {
      await service.removeExercise(e.id);
    }

    final afterDelete = await service.loadExercises();
    expect(afterDelete, isEmpty);
  });

  test('本地 JSON 损坏时回退默认值而不崩溃', () async {
    SharedPreferences.setMockInitialValues({
      'fitness.exercises.v1': '{not a valid json',
    });

    final list = await PreferencesService.instance.loadExercises();
    expect(list.length, 5);
  });

  test('并发新增不会互相覆盖（写操作串行）', () async {
    final service = PreferencesService.instance;
    await service.saveExercises(<ExerciseConfig>[]);

    await Future.wait([
      for (int i = 0; i < 10; i++)
        service.addExercise(
          ExerciseConfig(
            id: 'concurrent_$i',
            name: '并发$i',
            bodyPart: BodyPart.chest,
          ),
        ),
    ]);

    final list = await service.loadExercises();
    expect(list.length, 10);
  });

  test('写入进行中再入队仍会串行，读会等到写完成', () async {
    final service = PreferencesService.instance;
    await service.saveExercises(<ExerciseConfig>[]);

    // 不 await 写操作，立刻再入队一个读
    final pendingWrite = service.addExercise(
      const ExerciseConfig(id: 'w1', name: '写入中', bodyPart: BodyPart.back),
    );
    final list = await service.loadExercises();

    expect(list.any((e) => e.id == 'w1'), isTrue);
    await pendingWrite;
  });

  test('脏数据反序列化时被钳制到合法范围', () async {
    SharedPreferences.setMockInitialValues({
      'fitness.exercises.v1':
          '[{"id":"bad","name":"脏数据","bodyPartIndex":99,'
              '"targetSets":999,"weightKg":-5,"reps":0,"restSeconds":99999}]',
    });

    final list = await PreferencesService.instance.loadExercises();
    final item = list.single;

    expect(item.targetSets, inInclusiveRange(1, 20));
    expect(item.weightKg, inInclusiveRange(0, 1000));
    expect(item.reps, inInclusiveRange(1, 100));
    expect(item.restSeconds, inInclusiveRange(0, 600));
    expect(item.bodyPart, BodyPart.chest);
  });
}
