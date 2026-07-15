import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

enum EdgeDetectionState { searching, locked, capturing }

/// CustomPainter overlay drawing the neon-green document-edge bounding box
/// and auto-capture countdown ring on top of the live camera preview.
class ScanEdgeOverlay extends StatelessWidget {
  const ScanEdgeOverlay({
    super.key,
    this.state = EdgeDetectionState.searching,
    this.progress = 0.0,
    this.cornerInset = 28,
  });

  final EdgeDetectionState state;
  final double progress;
  final double cornerInset;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _EdgePainter(
          state: state,
          progress: progress,
          cornerInset: cornerInset,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({
    required this.state,
    required this.progress,
    required this.cornerInset,
  });

  final EdgeDetectionState state;
  final double progress;
  final double cornerInset;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final frameWidth = size.width * 0.78;
    final frameHeight = frameWidth * 1.414;
    final rect = Rect.fromCenter(
      center: center,
      width: frameWidth,
      height: frameHeight.clamp(0, size.height * 0.82),
    );

    final neon = Paint()
      ..color = CloakScanColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = state == EdgeDetectionState.locked ? 3 : 2;

    if (state == EdgeDetectionState.searching) {
      _drawCornerBrackets(canvas, rect, neon);
    } else {
      canvas.drawRect(
        rect.deflate(state == EdgeDetectionState.capturing ? 0 : 1),
        Paint()
          ..color = CloakScanColors.primary.withValues(alpha: 0.25)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(rect, neon);
      _drawCornerBrackets(canvas, rect, neon..strokeWidth = 4);
    }

    if (state == EdgeDetectionState.capturing || progress > 0) {
      _drawCountdownRing(canvas, center, rect);
    }
  }

  void _drawCornerBrackets(Canvas canvas, Rect rect, Paint paint) {
    final len = cornerInset;
    final points = <Offset>[
      rect.topLeft,
      rect.topRight,
      rect.bottomRight,
      rect.bottomLeft,
    ];
    for (var i = 0; i < 4; i++) {
      final p = points[i];
      final hDir = i == 0 || i == 3 ? 1 : -1;
      final vDir = i == 0 || i == 1 ? 1 : -1;
      canvas.drawLine(p, Offset(p.dx + hDir * len, p.dy), paint);
      canvas.drawLine(p, Offset(p.dx, p.dy + vDir * len), paint);
    }
  }

  void _drawCountdownRing(Canvas canvas, Offset center, Rect frame) {
    final ringRadius = 26.0;
    final ringCenter = Offset(center.dx, frame.bottom + 48);
    final clamped = progress.clamp(0.0, 1.0);

    canvas.drawCircle(
      ringCenter,
      ringRadius,
      Paint()
        ..color = CloakScanColors.background.withValues(alpha: 0.8)
        ..style = PaintingStyle.fill,
    );

    canvas.drawArc(
      Rect.fromCircle(center: ringCenter, radius: ringRadius),
      -math.pi / 2,
      2 * math.pi * clamped,
      false,
      Paint()
        ..color = CloakScanColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    final percent = (clamped * 100).round();
    final tp = TextPainter(
      text: TextSpan(
        text: '$percent%',
        style: CloakScanTheme.monoLabel.copyWith(
          color: CloakScanColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      ringCenter - Offset(tp.width / 2, tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _EdgePainter oldDelegate) =>
      oldDelegate.state != state || oldDelegate.progress != progress;
}
