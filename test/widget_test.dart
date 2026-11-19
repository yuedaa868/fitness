import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitness_app/main.dart';
import 'package:fitness_app/models/body_part.dart';
import 'package:fitness_app/models/exercise_config.dart';

void main() {
  testWidgets('App 能正常启动并显示首页标题', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const FitnessApp());
    await tester.pumpAndSettle();

    expect(find.text('健身记录'), findsWidgets);
  });

  test('ExerciseConfig 可序列化 / 反序列化', () {
    const cfg = ExerciseConfig(
      id: 'test-1',
      name: '测试动作',
      bodyPart: BodyPart.legs,
      targetSets: 4,
      weightKg: 62.5,
      reps: 12,
      restSeconds: 75,
    );

    final restored = ExerciseConfig.fromJson(cfg.toJson());

    expect(restored.id, cfg.id);
    expect(restored.name, cfg.name);
    expect(restored.bodyPart, cfg.bodyPart);
    expect(restored.targetSets, cfg.targetSets);
    expect(restored.weightKg, cfg.weightKg);
    expect(restored.reps, cfg.reps);
    expect(restored.restSeconds, cfg.restSeconds);
  });

  test('copyWith 返回新对象，原对象不变', () {
    final cfg = ExerciseConfig.defaults.first;
    final updated = cfg.copyWith(targetSets: 9, weightKg: 95);

    expect(updated.targetSets, 9);
    expect(updated.weightKg, 95);
    expect(cfg.targetSets, 5);
    expect(cfg.weightKg, 80);
    expect(identical(cfg, updated), isFalse);
  });
}
