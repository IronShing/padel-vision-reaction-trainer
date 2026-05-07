import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'drills.dart';

const double _visualHeight = 160;
const Color _bg = Color(0xFFF3F4F6);
const Color _ink = Color(0xFF111827);
const Color _muted = Color(0xFF9CA3AF);
const Color _eyeFill = Color(0xFFD1D5DB);

Widget ballTrackingVisual(DrillRenderState state) {
  return _Visual(painter: _BallTrackingPainter(phase: state.phase));
}

Widget nearFarVisual(DrillRenderState state) {
  final nearActive = state.tick % 6 < 3;
  return _Visual(painter: _NearFarPainter(nearActive: nearActive));
}

Widget peripheralVisual(DrillRenderState state) {
  return _Visual(painter: _PeripheralPainter(cue: state.cue));
}

Widget ballDropVisual(DrillRenderState state) {
  return _Visual(painter: _BallDropPainter());
}

Widget balanceVisual(DrillRenderState state) {
  return _Visual(painter: _BalancePainter());
}

class _Visual extends StatelessWidget {
  final CustomPainter painter;
  const _Visual({required this.painter});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _visualHeight,
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(painter: painter, size: Size.infinite),
    );
  }
}

class _BallTrackingPainter extends CustomPainter {
  final double phase;
  _BallTrackingPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final t = math.sin(phase).abs();
    final cx = size.width * (0.1 + 0.8 * t);
    final cy = size.height / 2;
    final r = size.height * 0.18;
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _ink);
  }

  @override
  bool shouldRepaint(covariant _BallTrackingPainter old) => old.phase != phase;
}

class _NearFarPainter extends CustomPainter {
  final bool nearActive;
  _NearFarPainter({required this.nearActive});

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final big = size.height * 0.32;
    final small = size.height * 0.18;
    canvas.drawCircle(
      Offset(size.width * 0.3, cy),
      nearActive ? big : small,
      Paint()..color = _ink,
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, cy),
      nearActive ? small : big,
      Paint()..color = _muted,
    );
  }

  @override
  bool shouldRepaint(covariant _NearFarPainter old) =>
      old.nearActive != nearActive;
}

class _PeripheralPainter extends CustomPainter {
  final String cue;
  _PeripheralPainter({required this.cue});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 120, height: 70),
      Paint()..color = _eyeFill,
    );
    canvas.drawCircle(Offset(cx, cy), 14, Paint()..color = _ink);
    _drawText(canvas, 'L', Offset(20, 20), 16);
    _drawText(canvas, 'R', Offset(size.width - 30, 20), 16);
    _drawText(canvas, cue, Offset(20, size.height - 30), 18);
    final tp = _layoutText(cue, 18);
    _drawTextLayout(
      canvas,
      tp,
      Offset(size.width - 20 - tp.width, size.height - 30),
    );
  }

  @override
  bool shouldRepaint(covariant _PeripheralPainter old) => old.cue != cue;
}

class _BallDropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.4;
    final r = size.height * 0.18;
    canvas.drawCircle(Offset(size.width * 0.33, cy), r, Paint()..color = _ink);
    canvas.drawCircle(Offset(size.width * 0.67, cy), r, Paint()..color = _ink);
    _drawCenteredText(canvas, 'A', Offset(size.width * 0.33, size.height - 20), 16);
    _drawCenteredText(canvas, 'B', Offset(size.width * 0.67, size.height - 20), 16);
  }

  @override
  bool shouldRepaint(covariant _BallDropPainter old) => false;
}

class _BalancePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final paint = Paint()..color = _ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, size.height * 0.45),
          width: 14,
          height: size.height * 0.55,
        ),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, size.height * 0.85),
          width: size.width * 0.3,
          height: 10,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = _muted,
    );
    canvas.drawCircle(Offset(cx, size.height * 0.18), 14, paint);
  }

  @override
  bool shouldRepaint(covariant _BalancePainter old) => false;
}

void _drawText(Canvas canvas, String text, Offset offset, double size) {
  final tp = _layoutText(text, size);
  _drawTextLayout(canvas, tp, offset);
}

void _drawCenteredText(
  Canvas canvas,
  String text,
  Offset center,
  double size,
) {
  final tp = _layoutText(text, size);
  tp.paint(canvas, center.translate(-tp.width / 2, -tp.height / 2));
}

TextPainter _layoutText(String text, double fontSize) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: _ink,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
  );
  tp.layout();
  return tp;
}

void _drawTextLayout(Canvas canvas, TextPainter tp, Offset offset) {
  tp.paint(canvas, offset);
}
