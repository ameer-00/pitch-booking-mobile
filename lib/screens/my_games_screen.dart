import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/async_view.dart';
import '../widgets/cancel_registration.dart';
import '../widgets/filter_tabs.dart';

class MyGamesScreen extends StatefulWidget {
  const MyGamesScreen({super.key, required this.api});

  final PitchApi api;

  @override
  State<MyGamesScreen> createState() => _MyGamesScreenState();
}

class _MyGamesScreenState extends State<MyGamesScreen> {
  bool _upcoming = true;

  Future<void> _cancel(MyRegistration registration, Future<void> Function() reload) async {
    final cancelled = await confirmAndCancel(context, widget.api, registration.gameId);
    if (cancelled && mounted) await reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenTitle('ألعابي'),
        FilterTabs<bool>(
          options: const [(true, 'الجاي'), (false, 'السابقة')],
          selected: _upcoming,
          onSelected: (upcoming) => setState(() => _upcoming = upcoming),
        ),
        Expanded(
          child: AsyncView<List<MyRegistration>>(
            key: ValueKey(_upcoming),
            load: () => widget.api.getMyRegistrations(upcoming: _upcoming),
            builder: (context, registrations, reload) => registrations.isEmpty
                ? EmptyList(
                    message: _upcoming
                        ? 'ما عندك ألعاب جاي. سجّل بلعبة من تبويب الألعاب.'
                        : 'ما لعبت من التطبيق لسا.',
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    itemCount: registrations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _RegistrationCard(
                      registration: registrations[index],
                      highlighted: _upcoming && index == 0,
                      status: _statusText(registrations[index]),
                      onCancel: () => _cancel(registrations[index], reload),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  String _statusText(MyRegistration registration) {
    if (registration.gameStatus == 'cancelled') return 'الملعب لغى اللعبة';
    if (registration.registrationStatus == 'cancelled') return 'تسجيل ملغي';
    if (registration.registrationStatus == 'no_show') return 'مسجّل عليك غياب';
    if (!_upcoming) return 'لعبتها';
    if (registration.canCancel) return 'بتقدر تلغي لحد ${formatTime(registration.cancelUntil)}';
    return 'فات وقت الإلغاء. للإلغاء اتصل بالملعب.';
  }
}

class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard({
    required this.registration,
    required this.highlighted,
    required this.status,
    required this.onCancel,
  });

  final MyRegistration registration;
  final bool highlighted;
  final String status;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final foreground = highlighted ? Colors.white : AppColors.ink;
    final secondary = highlighted ? Colors.white : AppColors.muted;
    final cancelColor = highlighted ? Colors.white : AppColors.danger;
    final small = TextStyle(fontSize: 14, height: 1.6, color: secondary);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.turf : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(relativeNight(registration.nightDate, DateTime.now()), style: small),
          Text(
            formatTime(registration.startsAt),
            style: displayStyle(highlighted ? 34 : 26, color: foreground),
          ),
          Text(
            '${registration.fieldName}، ${registration.area}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              height: 1.6,
              color: foreground,
            ),
          ),
          Text(formatPrice(registration.price), style: small),
          Divider(height: 28, color: highlighted ? AppColors.turfLine : AppColors.border),
          Row(
            children: [
              Expanded(child: Text(status, style: small.copyWith(fontSize: 13))),
              if (registration.canCancel) ...[
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cancelColor,
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: cancelColor, width: 1.5),
                  ),
                  child: const Text('إلغاء التسجيل'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
