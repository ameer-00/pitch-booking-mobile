import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/async_view.dart';
import '../widgets/favorite_button.dart';
import '../widgets/pitch.dart';
import 'game_details_screen.dart';

typedef _FieldPage = ({FieldDetails field, List<Game> games});

class FieldDetailsScreen extends StatelessWidget {
  const FieldDetailsScreen({super.key, required this.api, required this.fieldId});

  final PitchApi api;
  final int fieldId;

  Future<_FieldPage> _load() async {
    late final FieldDetails field;
    late final List<Game> games;
    await Future.wait<void>([
      api.getField(fieldId).then((value) => field = value),
      api.getGames(fieldId: fieldId).then((value) => games = value),
    ]);
    return (field: field, games: games);
  }

  Future<void> _launch(BuildContext context, Uri uri, String failure) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Reported below, like a false result.
    }
    if (!opened && context.mounted) showMessage(context, failure);
  }

  Future<void> _openGame(BuildContext context, Game game, Future<void> Function() reload) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameDetailsScreen(api: api, gameId: game.id)),
    );
    if (context.mounted) await reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.ground, scrolledUnderElevation: 0),
      body: AsyncView<_FieldPage>(
        load: _load,
        builder: (context, page, reload) {
          final (:field, :games) = page;
          final phone = field.contactPhone;
          final latitude = field.latitude;
          final longitude = field.longitude;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(height: 220, child: _Photos(urls: field.photoUrls)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(field.name, style: displayStyle(28))),
                        FavoriteButton(
                          api: api,
                          fieldId: field.id,
                          initialValue: field.isFavorite,
                        ),
                      ],
                    ),
                    Text(
                      field.area,
                      style: const TextStyle(fontSize: 15, height: 1.6, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (phone != null)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _launch(
                                context,
                                Uri(scheme: 'tel', path: phone),
                                'ما قدرنا نفتح الاتصال. رقم الملعب: $phone',
                              ),
                              child: const Text('اتصل بالملعب'),
                            ),
                          ),
                        if (phone != null && latitude != null && longitude != null)
                          const SizedBox(width: 10),
                        if (latitude != null && longitude != null)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _launch(
                                context,
                                Uri.https('www.google.com', '/maps/search/', {
                                  'api': '1',
                                  'query': '$latitude,$longitude',
                                }),
                                'ما قدرنا نفتح الخريطة.',
                              ),
                              child: const Text('افتح الموقع'),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'الألعاب الجاي',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17, height: 1.6),
                    ),
                    if (games.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('ما في ألعاب معلنة هلأ.', style: mutedStyle),
                      ),
                    for (final game in games)
                      _GameRow(game: game, onTap: () => _openGame(context, game, reload)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const PitchPlaceholder();
    return PageView(
      children: [
        for (final url in urls)
          Image.network(
            url,
            fit: BoxFit.cover,
            semanticLabel: 'صورة الملعب',
            errorBuilder: (_, _, _) => const PitchPlaceholder(),
          ),
      ],
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final night = relativeNight(game.nightDate, DateTime.now());
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatTime(game.startsAt), style: displayStyle(20)),
                  Text(
                    isAfterMidnight(game.startsAt) ? '$night، بعد نص الليل' : night,
                    style: mutedStyle,
                  ),
                ],
              ),
            ),
            Text(
              game.isFull ? 'اكتملت' : '${game.registeredCount} من ${game.capacity}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
