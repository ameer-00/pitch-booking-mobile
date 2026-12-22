import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/async_view.dart';
import '../widgets/filter_tabs.dart';
import '../widgets/game_card.dart';
import 'game_details_screen.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key, required this.api});

  final PitchApi api;

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  static const _nightsShown = 7;

  final _now = DateTime.now();
  late DateTime _night = tonight(_now);
  int? _areaId;

  Future<void> _open(Game game, Future<void> Function() reload) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameDetailsScreen(api: widget.api, gameId: game.id),
      ),
    );
    if (mounted) await reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScreenTitle('ألعاب ${relativeNight(_night, _now)}'),
        _NightPicker(
          nights: [for (var i = 0; i < _nightsShown; i++) addDays(tonight(_now), i)],
          now: _now,
          selected: _night,
          onSelected: (night) => setState(() => _night = night),
        ),
        const SizedBox(height: 8),
        AreaTabs(
          api: widget.api,
          selected: _areaId,
          onSelected: (areaId) => setState(() => _areaId = areaId),
        ),
        Expanded(
          child: AsyncView<List<Game>>(
            key: ValueKey((_night, _areaId)),
            load: () => widget.api.getGames(night: _night, areaId: _areaId),
            builder: (context, games, reload) => games.isEmpty
                ? const EmptyList(message: 'ما في ألعاب بهاي الليلة لسا. جرّب ليلة ثانية.')
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    itemCount: games.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => GameCard(
                      game: games[index],
                      onTap: () => _open(games[index], reload),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _NightPicker extends StatelessWidget {
  const _NightPicker({
    required this.nights,
    required this.now,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> nights;
  final DateTime now;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final (index, night) in nights.indexed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(index < 2 ? relativeNight(night, now) : weekdayName(night)),
                selected: night == selected,
                onSelected: (_) => onSelected(night),
                showCheckmark: false,
                selectedColor: AppColors.turf,
                backgroundColor: Colors.white,
                side: BorderSide(color: night == selected ? AppColors.turf : AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                labelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: night == selected ? Colors.white : AppColors.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
