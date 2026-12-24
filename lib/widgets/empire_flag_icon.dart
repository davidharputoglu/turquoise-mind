import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/flag_emblem.dart';
import '../models/rune_theme.dart';

/// Affiche le drapeau d'un empire turc.
///
/// Si une vraie image existe pour cet empire (`assets/images/flags/<id>.png`,
/// fournie au fur et à mesure), elle est utilisée directement. Sinon,
/// le drapeau est dessiné en vectoriel à partir des couleurs et de
/// l'emblème définis dans [RuneTheme] — un repli automatique qui ne
/// nécessite aucune modification de code à chaque nouvelle image reçue :
/// il suffit d'ajouter le fichier `<id>.png` dans ce dossier.
class EmpireFlagIcon extends StatelessWidget {
  final RuneTheme theme;
  final double width;
  final double height;
  final double borderRadius;

  const EmpireFlagIcon({
    super.key,
    required this.theme,
    this.width = 44,
    this.height = 30,
    this.borderRadius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black.withValues(alpha: 0.15)),
        ),
        child: Image.asset(
          'assets/images/flags/${theme.id}.png',
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Image pas encore fournie pour cet empire : dessin
            // vectoriel de repli, basé sur les couleurs et l'emblème.
            return CustomPaint(
              size: Size(width, height),
              painter: _FlagPainter(theme: theme),
            );
          },
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final RuneTheme theme;
  const _FlagPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final fieldPaint = Paint()..color = theme.accentColor;
    canvas.drawRect(Offset.zero & size, fieldPaint);

    final emblemPaint = Paint()
      ..color = theme.glyphColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = theme.glyphColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.05;

    final c = Offset(size.width / 2, size.height / 2);
    final w = size.width;
    final h = size.height;

    switch (theme.flagEmblem) {
      case FlagEmblem.plain:
        break;

      case FlagEmblem.dragon:
        final path = Path()
          ..moveTo(w * 0.15, h * 0.65)
          ..quadraticBezierTo(w * 0.30, h * 0.25, w * 0.50, h * 0.55)
          ..quadraticBezierTo(w * 0.68, h * 0.80, w * 0.82, h * 0.40);
        canvas.drawPath(path, strokePaint..strokeWidth = h * 0.09);
        // Petite tête triangulaire.
        final head = Path()
          ..moveTo(w * 0.82, h * 0.40)
          ..lineTo(w * 0.94, h * 0.32)
          ..lineTo(w * 0.86, h * 0.50)
          ..close();
        canvas.drawPath(head, emblemPaint);
        break;

      case FlagEmblem.crownedBird:
        final wing = Path()
          ..moveTo(w * 0.5, h * 0.75)
          ..quadraticBezierTo(w * 0.15, h * 0.55, w * 0.2, h * 0.25)
          ..quadraticBezierTo(w * 0.35, h * 0.45, w * 0.5, h * 0.45)
          ..quadraticBezierTo(w * 0.65, h * 0.45, w * 0.8, h * 0.25)
          ..quadraticBezierTo(w * 0.85, h * 0.55, w * 0.5, h * 0.75)
          ..close();
        canvas.drawPath(wing, emblemPaint);
        // Petite couronne.
        for (final dx in [-0.06, 0.0, 0.06]) {
          final tri = Path()
            ..moveTo(c.dx + dx * w, h * 0.18)
            ..lineTo(c.dx + (dx - 0.025) * w, h * 0.30)
            ..lineTo(c.dx + (dx + 0.025) * w, h * 0.30)
            ..close();
          canvas.drawPath(tri, emblemPaint);
        }
        break;

      case FlagEmblem.threeStars:
        _drawStar(canvas, Offset(w * 0.22, h * 0.28), h * 0.11, emblemPaint);
        _drawStar(canvas, Offset(w * 0.22, h * 0.50), h * 0.11, emblemPaint);
        _drawStar(canvas, Offset(w * 0.22, h * 0.72), h * 0.11, emblemPaint);
        break;

      case FlagEmblem.wolfHead:
        final snout = Path()
          ..moveTo(w * 0.25, h * 0.55)
          ..lineTo(w * 0.75, h * 0.40)
          ..lineTo(w * 0.60, h * 0.70)
          ..close();
        canvas.drawPath(snout, emblemPaint);
        final earL = Path()
          ..moveTo(w * 0.30, h * 0.50)
          ..lineTo(w * 0.30, h * 0.22)
          ..lineTo(w * 0.42, h * 0.42)
          ..close();
        final earR = Path()
          ..moveTo(w * 0.45, h * 0.42)
          ..lineTo(w * 0.50, h * 0.18)
          ..lineTo(w * 0.55, h * 0.42)
          ..close();
        canvas.drawPath(earL, emblemPaint);
        canvas.drawPath(earR, emblemPaint);
        canvas.drawCircle(
          Offset(w * 0.55, h * 0.52),
          h * 0.04,
          Paint()..color = theme.accentColor,
        );
        break;

      case FlagEmblem.archerRider:
        // Corps du cheval.
        final body = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(w * 0.45, h * 0.62), width: w * 0.5, height: h * 0.28),
          Radius.circular(h * 0.12),
        );
        canvas.drawRRect(body, emblemPaint);
        // Cavalier.
        canvas.drawCircle(Offset(w * 0.42, h * 0.28), h * 0.11, emblemPaint);
        canvas.drawRect(
          Rect.fromCenter(center: Offset(w * 0.42, h * 0.45), width: w * 0.12, height: h * 0.22),
          emblemPaint,
        );
        // Arc (tir vers l'arrière).
        final bow = Path()
          ..moveTo(w * 0.75, h * 0.30)
          ..quadraticBezierTo(w * 0.88, h * 0.50, w * 0.75, h * 0.72);
        canvas.drawPath(bow, strokePaint..strokeWidth = h * 0.05);
        break;

      case FlagEmblem.fiveStars:
        final positions = [
          Offset(w * 0.5, h * 0.20),
          Offset(w * 0.24, h * 0.42),
          Offset(w * 0.76, h * 0.42),
          Offset(w * 0.32, h * 0.72),
          Offset(w * 0.68, h * 0.72),
        ];
        for (final p in positions) {
          _drawStar(canvas, p, h * 0.10, emblemPaint);
        }
        break;

      case FlagEmblem.twoMasks:
        for (final dx in [0.32, 0.68]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(w * dx, h * 0.5), width: w * 0.22, height: h * 0.6),
            emblemPaint,
          );
          canvas.drawCircle(
              Offset(w * dx - w * 0.05, h * 0.42), h * 0.035, Paint()..color = theme.accentColor);
          canvas.drawCircle(
              Offset(w * dx + w * 0.05, h * 0.42), h * 0.035, Paint()..color = theme.accentColor);
        }
        break;

      case FlagEmblem.abstractMark:
        final diamond = Path()
          ..moveTo(c.dx, h * 0.18)
          ..lineTo(w * 0.72, h * 0.5)
          ..lineTo(c.dx, h * 0.82)
          ..lineTo(w * 0.28, h * 0.5)
          ..close();
        canvas.drawPath(diamond, strokePaint..strokeWidth = h * 0.06);
        canvas.drawLine(Offset(c.dx, h * 0.30), Offset(c.dx, h * 0.70), strokePaint);
        canvas.drawLine(Offset(w * 0.38, h * 0.5), Offset(w * 0.62, h * 0.5), strokePaint);
        break;

      case FlagEmblem.crescentAndPeacock:
        _drawCrescent(canvas, Offset(w * 0.22, h * 0.28), h * 0.16, emblemPaint);
        // Corps du paon + éventail de la queue.
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.60, h * 0.60), width: w * 0.16, height: h * 0.3),
          emblemPaint,
        );
        for (final angle in [-0.9, -0.5, -0.1, 0.3, 0.7]) {
          final dx = w * 0.60 + math.cos(angle) * w * 0.28;
          final dy = h * 0.55 + math.sin(angle) * h * 0.4 - h * 0.15;
          canvas.drawCircle(Offset(dx, dy), h * 0.035, emblemPaint);
        }
        break;

      case FlagEmblem.twoHeadedEagleWithBow:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: w * 0.22, height: h * 0.34),
          emblemPaint,
        );
        for (final side in [-1, 1]) {
          final wing = Path()
            ..moveTo(c.dx, h * 0.42)
            ..quadraticBezierTo(c.dx + side * w * 0.35, h * 0.20, c.dx + side * w * 0.42, h * 0.42)
            ..quadraticBezierTo(c.dx + side * w * 0.25, h * 0.40, c.dx, h * 0.55)
            ..close();
          canvas.drawPath(wing, emblemPaint);
          canvas.drawCircle(Offset(c.dx + side * w * 0.10, h * 0.24), h * 0.06, emblemPaint);
        }
        // Arc et flèche en bas.
        final bow = Path()
          ..moveTo(w * 0.30, h * 0.85)
          ..quadraticBezierTo(w * 0.5, h * 0.68, w * 0.70, h * 0.85);
        canvas.drawPath(bow, strokePaint..strokeWidth = h * 0.045);
        canvas.drawLine(Offset(w * 0.28, h * 0.80), Offset(w * 0.72, h * 0.80), strokePaint);
        break;

      case FlagEmblem.subtleMark:
        final diamond = Path()
          ..moveTo(c.dx, h * 0.32)
          ..lineTo(w * 0.60, h * 0.5)
          ..lineTo(c.dx, h * 0.68)
          ..lineTo(w * 0.40, h * 0.5)
          ..close();
        canvas.drawPath(diamond, strokePaint..strokeWidth = h * 0.045);
        break;

      case FlagEmblem.crescentAndDisc:
        _drawCrescent(canvas, Offset(c.dx, h * 0.32), h * 0.20, emblemPaint);
        canvas.drawCircle(Offset(c.dx, h * 0.70), h * 0.13, emblemPaint);
        break;

      case FlagEmblem.threeDiscs:
        canvas.drawCircle(Offset(c.dx, h * 0.28), h * 0.12, emblemPaint);
        canvas.drawCircle(Offset(w * 0.34, h * 0.68), h * 0.12, emblemPaint);
        canvas.drawCircle(Offset(w * 0.66, h * 0.68), h * 0.12, emblemPaint);
        break;

      case FlagEmblem.triangle:
        final tri = Path()
          ..moveTo(0, 0)
          ..lineTo(w * 0.55, h * 0.5)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(tri, emblemPaint);
        break;

      case FlagEmblem.crescentAndStar:
        _drawCrescent(canvas, Offset(w * 0.40, h * 0.5), h * 0.28, emblemPaint);
        _drawStar(canvas, Offset(w * 0.68, h * 0.5), h * 0.16, emblemPaint, points: 8);
        break;
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint, {int points = 5}) {
    final path = Path();
    final innerRadius = radius * 0.45;
    final totalPoints = points * 2;
    for (int i = 0; i < totalPoints; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = (math.pi / points) * i - math.pi / 2;
      final p = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawCrescent(Canvas canvas, Offset center, double radius, Paint paint) {
    final outerPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    final innerPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(center.dx + radius * 0.45, center.dy),
        radius: radius * 0.82,
      ));
    final crescent = Path.combine(PathOperation.difference, outerPath, innerPath);
    canvas.drawPath(crescent, paint);
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id;
}
