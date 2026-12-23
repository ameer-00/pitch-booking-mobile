import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'pitch.dart';

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tag = _tag;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(formatTime(game.startsAt), style: displayStyle(26)),
                        Text(
                          game.fieldName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 1.6),
                        ),
                        Text(
                          isAfterMidnight(game.startsAt) ? 'بعد نص الليل، ${game.area}' : game.area,
                          style: mutedStyle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatPrice(game.price),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 2),
                      ),
                      if (tag != null) ...[const SizedBox(height: 6), tag],
                    ],
                  ),
                ],
              ),
            ),
            SpotsStrip(filled: game.registeredCount, capacity: game.capacity),
          ],
        ),
      ),
    );
  }

  Widget? get _tag {
    if (game.isRegistered) return const _Tag('مسجّل', AppColors.turf, Colors.white);
    if (game.isFull) return const _Tag('اكتملت', Color(0xFFDDE6E0), Color(0xFF33483D));
    if (game.spotsLeft == 1) return const _Tag('ضايل مكان', AppColors.bib, AppColors.ink);
    if (game.spotsLeft == 2) return const _Tag('ضايل مكانين', AppColors.bib, AppColors.ink);
    return null;
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, height: 1.6, fontWeight: FontWeight.w600, color: foreground),
      ),
    );
  }
}
