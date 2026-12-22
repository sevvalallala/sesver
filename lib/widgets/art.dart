part of '../main.dart';

class Logo extends StatelessWidget {
  final double size;
  const Logo([this.size = 48, Key? key]) : super(key: key);
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$appName logosu',
    child: CustomPaint(size: Size.square(size), painter: Wave()),
  );
}

class Wave extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100);
    c.drawPath(
      Path()
        ..moveTo(50, 4)
        ..cubicTo(-2, 4, -9, 59, 17, 76)
        ..lineTo(12, 97)
        ..lineTo(39, 87)
        ..cubicTo(109, 98, 119, 4, 50, 4),
      Paint()..color = purple,
    );
    for (int i = 0; i < 5; i++) {
      final h = [7, 16, 25, 13, 6][i].toDouble();
      final x = 26.0 + i * 12;
      c.drawLine(
        Offset(x, 46 - h),
        Offset(x, 46 + h),
        Paint()
          ..color = i == 2 ? mint : Colors.white
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(Wave oldDelegate) => false;
}

const scenes = [
  'Parkta bisiklet gezisi',
  'Yağmurda yürüyüş',
  'Denizde yolculuk',
  'Otobüs durağı',
  'Kırda piknik',
  'Karlı dağda kayak',
  'Sabah koşusu',
  'Bahçede oyun',
  'Şehirde trafik',
  'Gölde balık tutma',
  'Okuma zamanı',
  'Günlük hedef',
  'İletişim',
];

class Scene extends StatelessWidget {
  final int index;
  const Scene(this.index, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: scenes[index],
    image: true,
    excludeSemantics: true,
    child: AspectRatio(
      aspectRatio: 5 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: CustomPaint(painter: Landscape(index)),
      ),
    ),
  );
}

/// Shared drawing primitives use a 300 × 180 view box for scenes.
class Drawing {
  final Canvas c;
  Drawing(this.c);
  static const dark = Color(0xff34285c),
      green = Color(0xff217969),
      coral = Color(0xffed725e),
      sun = Color(0xffffbd51),
      leaf = Color(0xff60b89a),
      cream = Color(0xfffff9ee),
      white = Colors.white;
  void oval(double x, double y, double rx, double ry, Color color) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      Paint()..color = color,
    );
  }

  void dot(double x, double y, double r, Color color) =>
      oval(x, y, r, r, color);
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double radius = 3,
  ]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  void line(
    double x,
    double y,
    double x2,
    double y2,
    Color color, [
    double width = 3,
  ]) {
    c.drawLine(
      Offset(x, y),
      Offset(x2, y2),
      Paint()
        ..color = color
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width,
    );
  }

  void fill(Path path, Color color) => c.drawPath(path, Paint()..color = color);
  void triangle(
    double x,
    double y,
    double x2,
    double y2,
    double x3,
    double y3,
    Color color,
  ) => fill(
    Path()
      ..moveTo(x, y)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..close(),
    color,
  );
  void tree(double x, double ground, double size) {
    c.save();
    c.translate(x, ground);
    c.scale(size);
    oval(0, -55, 24, 44, green);
    oval(-8, -59, 16, 35, leaf);
    line(0, -61, 0, 0, dark, 4);
    line(-11, -51, 0, -40, dark, 3);
    line(0, -31, 12, -43, dark, 3);
    c.restore();
  }

  void person(
    double x,
    double ground,
    double size, {
    bool active = false,
    bool sitting = false,
    Color shirt = purple,
  }) {
    c.save();
    c.translate(x, ground);
    c.scale(size);
    const skin = Color(0xffb86445);
    final stride = active ? 25.0 : 6.0;
    line(-3, -42, -stride, -4, dark, 10);
    line(-stride, -4, -stride + 7, -4, dark, 7);
    line(2, -42, sitting ? 21 : stride * .5, -25, purple, 11);
    line(sitting ? 21 : stride * .5, -25, stride, -5, purple, 9);
    line(stride, -4, stride + 8, -4, dark, 7);
    line(-3, -77, active ? -27 : -12, -57, shirt, 9);
    line(active ? -27 : -12, -57, active ? -32 : -11, -46, skin, 6);
    box(-12, -85, 25, 48, shirt, 10);
    line(1, -88, 1, -82, skin, 9);
    dot(2, -97, 13, skin);
    dot(-5, -104, 11, dark);
    box(-12, -110, 27, 10, dark, 6);
    dot(10, -96, 1.5, dark);
    line(7, -75, 15, -58, shirt, 10);
    line(15, -58, active ? 28 : 22, active ? -72 : -55, skin, 6);
    c.restore();
  }

  void transport(double x, double y, {bool bus = false, Color color = coral}) {
    c.save();
    c.translate(x, y);
    final w = bus ? 130.0 : 88.0;
    box(0, bus ? -77 : -36, w, bus ? 68 : 26, color, 9);
    if (!bus) {
      box(14, -53, 55, 24, color, 12);
    }
    for (int i = 0; i < (bus ? 5 : 2); i++) {
      box(
        (bus ? 6.0 : 20.0) + i * 24.0,
        bus ? -68 : -48,
        20,
        bus ? 28 : 14,
        blue,
        4,
      );
    }
    for (final dx in [18.0, w - 18]) {
      dot(dx, -10, 11, dark);
      dot(dx, -10, 5, white);
    }
    box(w - 8, -30, 8, 7, cream);
    c.restore();
  }

  void book() {
    box(0, 129, 300, 58, const Color(0xfff5c6ad));
    box(30, 14, 123, 103, cream, 12);
    box(36, 20, 111, 91, blue, 8);
    dot(67, 48, 18, sun);
    oval(89, 98, 50, 12, leaf);
    box(87, 19, 5, 93, cream);
    box(34, 67, 116, 5, cream);
    for (final j in [-1.0, 1.0]) {
      c.save();
      c.translate(63, 135);
      c.scale(j, 1);
      line(0, 0, 12, -38, green, 3);
      oval(15, -41, 8, 15, green);
      oval(6, -21, 9, 13, leaf);
      c.restore();
    }
    box(42, 114, 42, 34, coral, 8);
    box(39, 111, 48, 8, cream);
    oval(174, 160, 111, 10, const Color(0xffdba390));
    dot(271, 130, 16, purple);
    dot(271, 130, 10, const Color(0xfff5c6ad));
    box(226, 108, 44, 47, purple, 12);
    oval(248, 109, 22, 6, lav);
    oval(248, 110, 17, 4, dark);
    for (final x in [241.0, 252.0]) {
      line(x, 95, x + 4, 83, white);
    }
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(151, 153);
      c.scale(side, 1);
      fill(
        Path()
          ..moveTo(0, 5)
          ..lineTo(70, -2)
          ..lineTo(70, -77)
          ..quadraticBezierTo(29, -83, 0, -64),
        purple,
      );
      fill(
        Path()
          ..moveTo(0, 0)
          ..lineTo(63, -10)
          ..lineTo(63, -84)
          ..quadraticBezierTo(28, -88, 0, -72),
        cream,
      );
      for (int i = 0; i < 5; i++) {
        line(10, -58.0 + i * 9, 50, -66.0 + i * 9, lav, 3);
      }
      c.restore();
    }
    line(151, 87, 151, 155, purple, 3);
  }

  void draw(int n) {
    box(0, 0, 300, 180, n == 1 ? const Color(0xffb8cde5) : tint(n + 1), 0);
    if (n == 10) {
      book();
      return;
    }
    if (n == 12) {
      oval(150, 188, 163, 72, lav);
      person(54, 205, 1.22);
      c.save();
      c.translate(300, 0);
      c.scale(-1, 1);
      person(54, 205, 1.22, shirt: green);
      c.restore();
      box(49, 18, 112, 51, purple, 19);
      triangle(72, 65, 71, 82, 96, 65, purple);
      for (int i = 0; i < 5; i++) {
        final h = [5, 11, 16, 8, 4][i].toDouble();
        line(79.0 + i * 13, 43 - h, 79.0 + i * 13, 43 + h, mint, 6);
      }
      box(156, 50, 90, 44, white, 17);
      triangle(204, 90, 219, 105, 219, 90, white);
      for (int i = 0; i < 3; i++) {
        dot(185.0 + i * 16, 72, 4, purple);
      }
      return;
    }
    if (n != 1) {
      dot(n.isOdd ? 67 : 235, 39, 21, sun);
    }
    for (final x in [17.0, 124.0, 246.0]) {
      final y = x == 124 ? 39.0 : 19.0;
      box(x, y, 41, 10, white, 6);
      dot(x + 17, y - 1, 11, white);
      dot(x + 28, y + 1, 7, white);
    }
    oval(55, 138, 142, 72, lav);
    oval(243, 139, 141, 74, leaf);
    box(0, 125, 300, 64, mint, 0);
    if ([1, 3, 8].contains(n)) {
      for (int i = 0; i < 7; i++) {
        final x = 45.0 * i - 5;
        final y = 44.0 + ((i * 31) % 46);
        box(x, y, 43, 138 - y, i.isEven ? lav : cream);
        for (int j = 0; j < 2; j++) {
          for (int k = 0; k < 3; k++) {
            box(x + 8 + 16 * j, y + 8 + k * 16, 9, 10, const Color(0xff8277ae));
          }
        }
      }
      box(0, 127, 300, 55, const Color(0xff817b99), 0);
      for (int i = 0; i < 6; i++) {
        box(12.0 + i * 53, 168, 28, 3, cream);
      }
    } else if ([2, 9].contains(n)) {
      box(0, 113, 300, 70, const Color(0xff5d9ac6), 0);
      for (int i = 0; i < 16; i++) {
        line(
          (i * 53 % 290).toDouble(),
          119.0 + (i * 27 % 60),
          20.0 + (i * 53 % 290),
          119.0 + (i * 27 % 60),
          blue,
          2,
        );
      }
    } else if (n != 5) {
      tree(26, 136, .88);
      tree(274, 142, 1.18);
      tree(238, 128, .64);
      oval(163, 154, 134, 8, const Color(0xff82dab9));
      for (int i = 0; i < 8; i++) {
        dot(7 + (i * 41 % 300).toDouble(), 164.0 + (i * 13 % 19), 3, white);
      }
    }
    switch (n) {
      case 0:
        for (final x in [105.0, 202.0]) {
          dot(x, 128, 29, dark);
          dot(x, 128, 24, mint);
          dot(x, 128, 4, coral);
        }
        line(105, 128, 139, 97, coral, 5);
        line(105, 128, 153, 131, coral, 5);
        line(139, 97, 193, 96, coral, 5);
        line(153, 131, 193, 96, coral, 5);
        line(202, 128, 185, 79, dark, 4);
        line(174, 79, 190, 79, dark);
        person(136, 145, .78, sitting: true, shirt: purple);
        line(143, 86, 176, 78, purple, 7);
        dot(177, 78, 4, const Color(0xffb86445));
      case 1:
        for (int i = 0; i < 48; i++) {
          final x = (i * 79 % 300).toDouble();
          final y = (i * 19 % 120).toDouble();
          line(x, y, x - 3, y + 9, blue, 2);
        }
        person(142, 159, .92, active: true, shirt: sun);
        line(167, 97, 167, 16, dark, 4);
        fill(
          Path()
            ..moveTo(100, 57)
            ..cubicTo(104, 6, 225, 6, 231, 57)
            ..close(),
          coral,
        );
      case 2:
        box(114, 47, 21, 46, coral);
        box(160, 47, 21, 46, coral);
        box(87, 69, 114, 46, cream, 7);
        box(65, 88, 167, 30, white, 6);
        for (int i = 0; i < 7; i++) {
          box(78.0 + i * 21, 95, 12, 12, purple, 3);
        }
        fill(
          Path()
            ..moveTo(49, 113)
            ..lineTo(249, 113)
            ..lineTo(218, 143)
            ..lineTo(75, 143)
            ..close(),
          purple,
        );
        line(63, 124, 233, 124, coral, 5);
        line(56, 144, 233, 144, white);
      case 3:
        transport(126, 159, bus: true, color: sun);
        line(45, 144, 45, 58, dark, 4);
        dot(45, 60, 14, dark);
        box(36, 57, 18, 6, white);
        person(83, 150, .73);
      case 4:
        box(65, 135, 158, 28, coral, 8);
        for (int i = 0; i < 7; i++) {
          box(74.0 + i * 22, 135, 5, 28, pink);
        }
        dot(162, 91, 25, dark);
        dot(162, 91, 20, leaf);
        box(125, 89, 74, 52, sun, 8);
        for (int i = 0; i < 3; i++) {
          line(129, 98.0 + i * 13, 195, 98.0 + i * 13, const Color(0xffc5793a));
        }
        dot(111, 133, 13, coral);
        line(111, 122, 115, 115, green);
        box(83, 105, 15, 39, purple, 5);
        box(86, 94, 9, 19, purple);
      case 5:
        triangle(-60, 145, 69, 13, 196, 145, purple);
        triangle(30, 53, 69, 13, 108, 53, white);
        triangle(100, 160, 216, 38, 339, 160, lav);
        triangle(190, 65, 216, 38, 243, 65, white);
        triangle(-190, 180, 300, 75, 300, 180, white);
        for (int i = 0; i < 32; i++) {
          dot((i * 37 % 300).toDouble(), (i * 53 % 134).toDouble(), 2, white);
        }
        c.save();
        c.translate(163, 132);
        c.rotate(-.19);
        person(0, 0, .82, active: true, shirt: coral);
        line(-40, 0, 46, 0, dark, 5);
        line(-25, -40, -50, -1, green);
        line(24, -55, 9, -1, green);
        c.restore();
      case 6:
        box(61, 77, 75, 55, cream);
        triangle(52, 78, 99, 45, 145, 78, coral);
        box(74, 95, 20, 37, purple);
        box(104, 95, 20, 18, blue);
        person(175, 154, 1.05, active: true, shirt: green);
      case 7:
        person(103, 154, .78, active: true, shirt: purple);
        dot(157, 123, 17, white);
        dot(157, 123, 7, dark);
        dot(145, 115, 3, dark);
        dot(167, 113, 4, dark);
        dot(161, 136, 4, dark);
        c.save();
        c.translate(300, 0);
        c.scale(-1, 1);
        person(93, 154, .71, active: true, shirt: coral);
        c.restore();
      case 8:
        transport(8, 149, color: sun);
        transport(115, 156, color: coral);
        line(254, 50, 254, 154, dark, 6);
        box(237, 40, 34, 80, dark, 7);
        for (int i = 0; i < 3; i++) {
          dot(254, 55.0 + i * 25, 9, [coral, sun, mint][i]);
        }
      case 9:
        tree(30, 129, .92);
        person(128, 145, .74, sitting: true);
        line(143, 103, 205, 49, dark);
        line(205, 49, 224, 141, cream, 1.5);
        dot(224, 141, 5, coral);
        fill(
          Path()
            ..moveTo(61, 119)
            ..lineTo(196, 119)
            ..lineTo(174, 143)
            ..lineTo(88, 143)
            ..close(),
          purple,
        );
        line(61, 119, 196, 119, sun, 5);
      case 11:
        fill(
          Path()
            ..moveTo(70, 180)
            ..cubicTo(209, 123, 58, 128, 167, 92)
            ..cubicTo(104, 126, 271, 122, 170, 180),
          cream,
        );
        line(168, 92, 168, 26, dark, 5);
        triangle(169, 26, 221, 41, 169, 57, coral);
        person(116, 157, .65, active: true);
    }
  }
}

class Landscape extends CustomPainter {
  final int index;
  Landscape(this.index);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 180);
    Drawing(canvas).draw(index);
    canvas.restore();
  }

  @override
  bool shouldRepaint(Landscape oldDelegate) => index != oldDelegate.index;
}

Widget picture(int n, [double size = 86]) {
  final item = items[n];
  return Semantics(
    image: true,
    label: item.$1,
    excludeSemantics: true,
    child: Center(
      widthFactor: 1,
      child: const [0, 1, 22, 36, 39, 41, 42].contains(n)
          ? CustomPaint(size: Size.square(size), painter: ObjectArt(n))
          : Icon(
              item.$4,
              size: size,
              color: n == 0
                  ? const Color(0xffb82f46)
                  : [
                      purple,
                      const Color(0xff975127),
                      const Color(0xff216754),
                      const Color(0xff265d95),
                    ][n % 4],
            ),
    ),
  );
}

class ObjectArt extends CustomPainter {
  final int n;
  ObjectArt(this.n);
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100);
    final p = Paint()..color = const Color(0xff308254);
    final d = Drawing(c);
    if (n == 0) {
      d.line(48, 28, 54, 9, Drawing.dark, 5);
      d.oval(39, 14, 13, 6, Drawing.green);
      d.fill(
        Path()
          ..moveTo(50, 26)
          ..cubicTo(-5, -1, 1, 108, 50, 91)
          ..cubicTo(99, 108, 105, -1, 50, 26),
        const Color(0xffc33441),
      );
      d.oval(27, 42, 4, 9, pink);
    } else if (n == 1) {
      d.triangle(12, 55, 12, 8, 48, 37, Drawing.sun);
      d.triangle(88, 55, 88, 8, 52, 37, Drawing.sun);
      d.oval(50, 58, 42, 34, Drawing.sun);
      d.dot(33, 53, 4, ink);
      d.dot(67, 53, 4, ink);
      d.triangle(43, 64, 57, 64, 50, 71, ink);
      d.line(50, 71, 42, 76, ink);
      d.line(50, 71, 58, 76, ink);
      for (final y in [63.0, 72.0]) {
        d.line(5, y, 30, y, ink, 2);
        d.line(70, y, 95, y, ink, 2);
      }
    } else if (n == 22) {
      d.line(20, 49, 80, 49, ink, 7);
      d.line(7, 49, 17, 22, ink, 6);
      d.line(93, 49, 83, 22, ink, 6);
      for (final x in [26.0, 74.0]) {
        d.dot(x, 56, 22, ink);
        d.dot(x, 56, 16, blue);
      }
    } else if (n == 36) {
      d.box(24, 15, 52, 76, purple);
      d.line(19, 26, 8, 76, purple, 15);
      d.line(81, 26, 92, 76, purple, 15);
      d.triangle(36, 15, 64, 15, 50, 52, lav);
      d.line(50, 52, 50, 90, lav, 2);
      d.line(30, 68, 40, 68, lav);
      d.line(60, 68, 70, 68, lav);
    } else if (n == 39) {
      d.triangle(61, 50, 94, 24, 94, 76, Drawing.coral);
      d.oval(41, 50, 36, 24, Drawing.sun);
      d.dot(22, 45, 4, ink);
      d.line(40, 38, 40, 62, Drawing.coral, 5);
      d.line(52, 38, 52, 62, Drawing.coral, 5);
    } else if (n == 41) {
      for (final (r, color) in [
        (48.0, p.color),
        (42.0, Colors.white),
        (39.0, Colors.red),
      ]) {
        c.drawArc(
          Rect.fromCircle(center: const Offset(50, 32), radius: r),
          0,
          math.pi,
          true,
          p..color = color,
        );
      }
      for (final x in [28.0, 48.0, 68.0]) {
        c.drawCircle(Offset(x, 48), 3, p..color = ink);
      }
    } else {
      c.drawPath(
        Path()
          ..moveTo(50, 14)
          ..cubicTo(25, 14, 45, 35, 21, 55)
          ..cubicTo(-10, 112, 110, 112, 79, 55)
          ..cubicTo(55, 35, 75, 14, 50, 14),
        p,
      );
      c.drawOval(const Rect.fromLTWH(48, 4, 22, 10), p..color = ink);
    }
  }

  @override
  bool shouldRepaint(ObjectArt oldDelegate) => n != oldDelegate.n;
}
