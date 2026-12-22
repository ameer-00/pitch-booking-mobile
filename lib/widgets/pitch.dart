import 'package:flutter/material.dart';

import '../theme.dart';

/// The 12 places of a game in one row, filled for each registered player.
class SpotsStrip extends StatelessWidget {
  const SpotsStrip({super.key, required this.filled, required this.capacity});

  final int filled;
  final int capacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: AppColors.turf,
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < capacity; i++)
                    Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < filled ? AppColors.bib : null,
                        border: Border.all(
                          width: 2,
                          color: i < filled ? AppColors.bib : AppColors.emptySpot,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '$filled من $capacity',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// A pitch seen from above. It shows how many places are taken, not real positions.
class FormationPitch extends StatelessWidget {
  const FormationPitch({super.key, required this.filled, required this.capacity});

  final int filled;
  final int capacity;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$filled لاعبين مسجلين من $capacity',
      child: AspectRatio(
        aspectRatio: 350 / 330,
        child: CustomPaint(painter: _PitchPainter(filled: filled)),
      ),
    );
  }
}

/// Stands in for a field that has no photo.
class PitchPlaceholder extends StatelessWidget {
  const PitchPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: ColoredBox(
        color: AppColors.turf,
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CustomPaint(size: Size.infinite, painter: _PitchPainter(sideways: true)),
        ),
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter({this.filled, this.sideways = false});

  /// Null draws the lines alone.
  final int? filled;
  final bool sideways;

  /// One team's half as fractions of the pitch: keeper first.
  static const _half = [
    Offset(.5, .075),
    Offset(.257, .19),
    Offset(.743, .19),
    Offset(.257, .33),
    Offset(.743, .33),
    Offset(.5, .405),
  ];

  /// Fills both teams evenly.
  static final List<Offset> _spots = [
    for (final spot in _half) ...[spot, Offset(spot.dx, 1 - spot.dy)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.turfLine;

    canvas.save();
    var pitch = size;
    if (sideways) {
      canvas
        ..translate(size.width, 0)
        ..rotate(1.5707963267948966);
      pitch = Size(size.height, size.width);
    }
    final w = pitch.width;
    final h = pitch.height;
    canvas
      ..drawRect(Offset.zero & pitch, line)
      ..drawLine(Offset(0, h / 2), Offset(w, h / 2), line)
      ..drawCircle(Offset(w / 2, h / 2), pitch.shortestSide * .09, line)
      ..drawRect(Rect.fromLTWH(w * .3, 0, w * .4, h * .135), line)
      ..drawRect(Rect.fromLTWH(w * .3, h * .865, w * .4, h * .135), line);
    canvas.restore();

    final count = filled;
    if (count == null) return;
    final radius = size.width * .037;
    final taken = Paint()..color = AppColors.bib;
    final ground = Paint()..color = AppColors.turf;
    final empty = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.emptySpot;
    for (final (index, spot) in _spots.indexed) {
      final center = Offset(spot.dx * size.width, spot.dy * size.height);
      if (index < count) {
        canvas.drawCircle(center, radius, taken);
      } else {
        canvas
          ..drawCircle(center, radius, ground)
          ..drawCircle(center, radius, empty);
      }
    }
  }

  @override
  bool shouldRepaint(_PitchPainter old) => old.filled != filled || old.sideways != sideways;
}
