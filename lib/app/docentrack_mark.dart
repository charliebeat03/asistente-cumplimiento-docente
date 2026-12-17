import 'package:flutter/material.dart';

/// Marca vectorial de DocenTrack, compartida por la app y la pantalla inicial.
class DocenTrackMark extends StatelessWidget {
  const DocenTrackMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _DocenTrackMarkPainter()),
      );
}

class _DocenTrackMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale);
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(2, 2, 96, 96),
      const Radius.circular(25),
    );
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF123B78), Color(0xFF071A3E)],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    canvas.drawRRect(rect, background);
    final orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Color(0xFF20E3C2), Color(0xFF16A9F5)],
      ).createShader(const Rect.fromLTWH(8, 8, 84, 84));
    final orbitPath = Path()
      ..moveTo(18, 27)
      ..cubicTo(29, 8, 62, 4, 82, 21);
    canvas.drawPath(orbitPath, orbit);
    final orbitBottom = Path()
      ..moveTo(18, 79)
      ..cubicTo(38, 96, 68, 93, 82, 74);
    canvas.drawPath(orbitBottom, orbit);
    final bookFill = Paint()..color = const Color(0xFFF5FAFF);
    final book = Path()
      ..moveTo(17, 39)
      ..quadraticBezierTo(33, 33, 49, 43)
      ..lineTo(49, 79)
      ..quadraticBezierTo(32, 69, 17, 76)
      ..close()
      ..moveTo(51, 43)
      ..quadraticBezierTo(67, 33, 83, 39)
      ..lineTo(83, 76)
      ..quadraticBezierTo(68, 69, 51, 79)
      ..close();
    canvas.drawPath(book, bookFill);
    final spine = Paint()
      ..color = const Color(0xFFB7D6F5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 44), const Offset(50, 78), spine);
    final check = Path()
      ..moveTo(35, 56)
      ..lineTo(45, 65)
      ..lineTo(68, 43);
    final checkPaint = Paint()
      ..color = const Color(0xFF00D9B1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(check, checkPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// AppBar de marca consistente en todos los módulos principales.
AppBar docenTrackAppBar(String section,
        {List<Widget>? actions, PreferredSizeWidget? bottom}) =>
    AppBar(
      leadingWidth: 58,
      leading: Builder(
        builder: (context) {
          if (Navigator.of(context).canPop()) {
            return IconButton(
              tooltip: 'Volver',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
            );
          }
          return const Padding(
            padding: EdgeInsets.only(left: 12, top: 7, bottom: 7),
            child: DocenTrackMark(size: 42),
          );
        },
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'DocenTrack',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          Text(
            section,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
      actions: actions,
      bottom: bottom,
    );
