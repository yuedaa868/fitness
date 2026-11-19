/// 训练部位枚举。
///
/// 与 body_silhouette.dart 中的剪影绘制一一对应。
/// index 用于 JSON 序列化（chest=0, back=1, legs=2, shoulders=3, arms=4）。
enum BodyPart { chest, back, legs, shoulders, arms }

extension BodyPartX on BodyPart {
  /// 枚举值在列表中的 index，用于 JSON 存储
  int get index => BodyPart.values.indexOf(this);

  /// 中文名，用于 UI 显示
  String get label {
    switch (this) {
      case BodyPart.chest:
        return '胸部';
      case BodyPart.back:
        return '背部';
      case BodyPart.legs:
        return '腿部';
      case BodyPart.shoulders:
        return '肩部';
      case BodyPart.arms:
        return '手臂';
    }
  }

  /// 简短的英文标识，用于副标题显示
  String get englishLabel {
    switch (this) {
      case BodyPart.chest:
        return 'Chest';
      case BodyPart.back:
        return 'Back';
      case BodyPart.legs:
        return 'Legs';
      case BodyPart.shoulders:
        return 'Shoulders';
      case BodyPart.arms:
        return 'Arms';
    }
  }

  /// 所有部位列表，用于选择器
  static const List<BodyPart> all = [
    BodyPart.chest,
    BodyPart.back,
    BodyPart.legs,
    BodyPart.shoulders,
    BodyPart.arms,
  ];

  /// 从 index 恢复枚举值（反序列化）
  static BodyPart fromIndex(int i) {
    if (i >= 0 && i < BodyPart.values.length) {
      return BodyPart.values[i];
    }
    return BodyPart.chest;
  }
}
