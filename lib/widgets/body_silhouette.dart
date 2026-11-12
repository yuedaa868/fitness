import 'package:flutter/material.dart';

/// 训练部位（决定哪个部位被红色填涂）
enum BodyPart { chest, back, legs, shoulders, arms }

/// 简笔画人形剪影图标。
///
/// 用 CustomPainter 在 40×40 的画布里画线条：
///   - 身体轮廓  #49454F（onSurfaceVariant）
///   - 训练部位  #B3261E（Material 3 error 红）
///   - 杠铃/哑铃 #1D1B20（onSurface）
///
/// 注意：这是本项目唯一一个超出「基础组件」范围的类。
/// 如果课程不允许用 CustomPainter，可以换成 Icon(Icons.fitness_center)，
/// 但那样就没有「哪个部位在练」的信息了。
class BodySilhouette extends StatelessWidget {
  const BodySilhouette({super.key, required this.part, this.size = 40});

  final BodyPart part;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SilhouettePainter(part)),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.part);

  final BodyPart part;

  static const Color _body = Color(0xFF49454F);
  static const Color _hot = Color(0xFFB3261E);
  static const Color _gear = Color(0xFF1D1B20);

  @override
  void paint(Canvas canvas, Size size) {
    // 统一缩放到 40×40 的坐标系，这样图标放大缩小都不变形
    final double scale = size.width / 40.0;
    canvas.save();
    canvas.scale(scale, scale);

    final Paint bodyStroke = Paint()
      ..color = _body
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final Paint bodyFill = Paint()..color = _body;
    final Paint hotFill = Paint()..color = _hot;
    final Paint hotStroke = Paint()
      ..color = _hot
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    final Paint gearStroke = Paint()
      ..color = _gear
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final Paint gearFill = Paint()..color = _gear;

    void line(Paint paint, double x1, double y1, double x2, double y2) {
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }

    void dot(Paint paint, double cx, double cy, double r) {
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }

    switch (part) {
      // ---------- 卧推：胸部高亮 ----------
      case BodyPart.chest:
        line(gearStroke, 6, 13.5, 34, 13.5); // 杠铃杆
        dot(gearFill, 7, 13.5, 2); // 配重片
        dot(gearFill, 33, 13.5, 2);
        dot(bodyFill, 20, 7, 3.2); // 头
        line(bodyStroke, 20, 10.2, 20, 23); // 躯干
        line(bodyStroke, 14, 32, 19, 23.5); // 腿
        line(bodyStroke, 26, 32, 21, 23.5);
        line(bodyStroke, 20, 13, 14.5, 13.5); // 手臂推向杠铃
        line(bodyStroke, 20, 13, 25.5, 13.5);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(20, 15.5), width: 12, height: 7.5),
          hotFill,
        );
        break;

      // ---------- 硬拉：背部高亮 ----------
      case BodyPart.back:
        line(gearStroke, 6, 32, 34, 32);
        dot(gearFill, 7, 32, 2);
        dot(gearFill, 33, 32, 2);
        line(bodyStroke, 20, 23, 25, 12); // 弯腰躯干
        dot(bodyFill, 26, 9.5, 3.2);
        line(bodyStroke, 20, 23, 18, 32); // 腿
        line(bodyStroke, 20, 23, 23, 32);
        line(bodyStroke, 23.5, 15, 22, 31); // 手臂抓杆
        line(bodyStroke, 25.5, 17, 24, 31);
        line(hotStroke, 21, 21, 24.5, 13.5); // 背部高亮
        break;

      // ---------- 深蹲：腿部高亮 ----------
      case BodyPart.legs:
        line(gearStroke, 6, 12, 34, 12); // 肩上杠铃
        dot(gearFill, 7, 12, 2);
        dot(gearFill, 33, 12, 2);
        dot(bodyFill, 20, 8, 3.2);
        line(bodyStroke, 20, 11.2, 20, 20); // 躯干
        line(bodyStroke, 20, 14, 15, 12.5); // 扶杠的手臂
        line(bodyStroke, 20, 14, 25, 12.5);
        line(hotStroke, 20, 20, 15.5, 27); // 左腿（弯曲）
        line(hotStroke, 15.5, 27, 16.5, 34);
        line(hotStroke, 20, 20, 24.5, 27); // 右腿
        line(hotStroke, 24.5, 27, 23.5, 34);
        break;

      // ---------- 哑铃肩推：肩部高亮 ----------
      case BodyPart.shoulders:
        dot(bodyFill, 20, 9, 3.2);
        line(bodyStroke, 20, 12.2, 20, 23);
        line(bodyStroke, 20, 23, 17, 32); // 腿
        line(bodyStroke, 20, 23, 23, 32);
        line(bodyStroke, 20, 13, 13.5, 8); // 手臂上推
        line(bodyStroke, 20, 13, 26.5, 8);
        dot(gearFill, 12.5, 6.5, 2.4); // 哑铃
        dot(gearFill, 27.5, 6.5, 2.4);
        dot(hotFill, 14, 12.5, 2.8); // 肩部高亮
        dot(hotFill, 26, 12.5, 2.8);
        break;

      // ---------- 引体向上：手臂高亮 ----------
      case BodyPart.arms:
        line(gearStroke, 2, 3, 38, 3); // 单杠
        dot(bodyFill, 20, 8.5, 3);
        line(hotStroke, 14, 3, 20, 12.5); // 手臂高亮
        line(hotStroke, 26, 3, 20, 12.5);
        line(bodyStroke, 20, 13, 20, 24); // 躯干
        line(bodyStroke, 20, 24, 17, 33); // 腿
        line(bodyStroke, 20, 24, 23, 33);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter oldDelegate) {
    return oldDelegate.part != part;
  }
}
