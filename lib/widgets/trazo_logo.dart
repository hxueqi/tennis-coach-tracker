import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Símbolo de Trazo: una T trazada con un solo gesto (rejilla de 512).
class TrazoSymbol extends StatelessWidget {
  const TrazoSymbol({super.key, this.size = 64, this.color = AppColors.green, this.dotColor = AppColors.limeDeep});

  final double size;
  final Color color;
  final Color dotColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size * 334 / 388,
    child: CustomPaint(painter: _SymbolPainter(color, dotColor)),
  );
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.color, this.dot);
  final Color color;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox="62 90 388 334"
    final s = size.width / 388;
    canvas
      ..scale(s)
      ..translate(-62, -90);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 48
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(110, 138), const Offset(376, 138), stroke);
    final stem = Path()
      ..moveTo(236, 138)
      ..lineTo(236, 288)
      ..arcToPoint(const Offset(308, 360), radius: const Radius.circular(72), clockwise: false);
    canvas.drawPath(stem, stroke);
    canvas.drawCircle(const Offset(386, 360), 40, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_SymbolPainter old) => old.color != color || old.dot != dot;
}

/// Logotipo «trazo» con trazo monolínea del mismo grosor que el símbolo.
class TrazoWordmark extends StatelessWidget {
  const TrazoWordmark({super.key, this.height = 32, this.color = AppColors.green});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Trazo',
    child: SizedBox(
      width: height * 468 / 130,
      height: height,
      child: CustomPaint(painter: _WordmarkPainter(color)),
    ),
  );
}

class _WordmarkPainter extends CustomPainter {
  _WordmarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox="-11 11 468 130"
    final s = size.height / 130;
    canvas
      ..scale(s)
      ..translate(11, -11);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // t
    canvas.drawLine(const Offset(0, 50), const Offset(46, 50), p);
    canvas.drawPath(
      Path()
        ..moveTo(20, 22)
        ..lineTo(20, 104)
        ..arcToPoint(const Offset(46, 130), radius: const Radius.circular(26), clockwise: false)
        ..lineTo(52, 130),
      p,
    );
    // r
    canvas.drawLine(const Offset(84, 50), const Offset(84, 130), p);
    canvas.drawPath(
      Path()
        ..moveTo(84, 88)
        ..arcToPoint(const Offset(122, 50), radius: const Radius.circular(38)),
      p,
    );
    // a
    canvas.drawCircle(const Offset(196, 90), 40, p);
    canvas.drawLine(const Offset(236, 50), const Offset(236, 130), p);
    // z
    canvas.drawPath(
      Path()
        ..moveTo(274, 50)
        ..lineTo(334, 50)
        ..lineTo(274, 130)
        ..lineTo(334, 130),
      p,
    );
    // o
    canvas.drawCircle(const Offset(406, 90), 40, p);
  }

  @override
  bool shouldRepaint(_WordmarkPainter old) => old.color != color;
}
