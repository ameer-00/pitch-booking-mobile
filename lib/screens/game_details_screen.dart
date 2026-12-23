import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/async_view.dart';
import '../widgets/cancel_registration.dart';
import '../widgets/pitch.dart';
import 'field_details_screen.dart';

class GameDetailsScreen extends StatelessWidget {
  const GameDetailsScreen({super.key, required this.api, required this.gameId});

  final PitchApi api;
  final int gameId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل اللعبة'),
        titleTextStyle: const TextStyle(
          fontFamily: 'ReadexPro',
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: Colors.white,
        ),
        centerTitle: true,
        backgroundColor: AppColors.turf,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      body: AsyncView<Game>(
        load: () => api.getGame(gameId),
        builder: (context, game, reload) => Column(
          children: [
            Expanded(
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  _PitchHeader(game: game),
                  _GameInfo(
                    game: game,
                    onOpenField: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FieldDetailsScreen(api: api, fieldId: game.fieldId),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _RegistrationBar(api: api, game: game, onChanged: reload),
          ],
        ),
      ),
    );
  }
}

class _PitchHeader extends StatelessWidget {
  const _PitchHeader({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.turf,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FormationPitch(filled: game.registeredCount, capacity: game.capacity),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Text(
              '${game.registeredCount} من ${game.capacity} لاعب',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameInfo extends StatelessWidget {
  const _GameInfo({required this.game, required this.onOpenField});

  final Game game;
  final VoidCallback onOpenField;

  @override
  Widget build(BuildContext context) {
    final night = 'ليلة ${formatNight(game.nightDate)}';
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatTime(game.startsAt)} لحد ${formatTime(game.endsAt)}',
            style: displayStyle(28),
          ),
          Text(
            isAfterMidnight(game.startsAt) ? '$night، بعد نص الليل' : night,
            style: const TextStyle(fontSize: 15, height: 1.6),
          ),
          const Divider(height: 32, color: AppColors.border),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InkWell(
                  onTap: onOpenField,
                  child: _Info(label: 'الملعب', value: game.fieldName, note: game.area, link: true),
                ),
              ),
              Expanded(child: _Info(label: 'سعر اللاعب', value: formatPrice(game.price))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value, this.note, this.link = false});

  final String label;
  final String value;
  final String? note;
  final bool link;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: mutedStyle),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            fontWeight: FontWeight.w600,
            color: link ? AppColors.turf : AppColors.ink,
            decoration: link ? TextDecoration.underline : null,
          ),
        ),
        if (note != null) Text(note!, style: mutedStyle),
      ],
    );
  }
}

class _RegistrationBar extends StatefulWidget {
  const _RegistrationBar({required this.api, required this.game, required this.onChanged});

  final PitchApi api;
  final Game game;
  final Future<void> Function() onChanged;

  @override
  State<_RegistrationBar> createState() => _RegistrationBarState();
}

class _RegistrationBarState extends State<_RegistrationBar> {
  /// Clears this bar, including its note.
  static const _messageMargin = 130.0;

  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    // Reload even after a failure: the game may have filled up meanwhile.
    await widget.onChanged();
    if (mounted) setState(() => _busy = false);
  }

  void _showMessage(String message) =>
      showMessage(context, message, bottomMargin: _messageMargin);

  Future<void> _register() async {
    try {
      await widget.api.register(widget.game.id);
      if (mounted) _showMessage('سجّلناك باللعبة.');
    } catch (error) {
      if (mounted) _showMessage(errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final now = DateTime.now();
    final canCancel = !now.isAfter(game.cancelUntil);

    final (String label, VoidCallback? action, String? note) = switch (game) {
      Game(isCancelled: true) => ('اللعبة ملغية', null, null),
      _ when game.hasStarted(now) => ('بلّشت اللعبة', null, null),
      Game(isRegistered: true) when canCancel => (
          'إلغاء التسجيل',
          () => _run(
                () => confirmAndCancel(
                  context,
                  widget.api,
                  game.id,
                  messageMargin: _messageMargin,
                ),
              ),
          'إنت مسجّل. بتقدر تلغي لحد ${formatTime(game.cancelUntil)}',
        ),
      Game(isRegistered: true) => ('إنت مسجّل', null, 'فات وقت الإلغاء. للإلغاء اتصل بالملعب.'),
      Game(isFull: true) => ('اكتملت اللعبة', null, null),
      _ => (
          'سجّلني باللعبة',
          () => _run(_register),
          canCancel
              ? 'بتقدر تلغي لحد ${formatTime(game.cancelUntil)}'
              : 'ما بتقدر تلغي من التطبيق بعد التسجيل، ضايل أقل من 3 ساعات.',
        ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (game.isRegistered && canCancel && !game.isCancelled)
              OutlinedButton(
                onPressed: _busy ? null : action,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger, width: 1.5),
                  minimumSize: const Size.fromHeight(54),
                ),
                child: Text(label),
              )
            else
              FilledButton(onPressed: _busy ? null : action, child: Text(label)),
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(note, textAlign: TextAlign.center, style: mutedStyle),
            ],
          ],
        ),
      ),
    );
  }
}
