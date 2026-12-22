import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/filter_tabs.dart';
import '../widgets/name_form.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.api,
    required this.profile,
    required this.onProfileChanged,
    required this.onSignOut,
  });

  final PitchApi api;
  final UserProfile profile;
  final ValueChanged<UserProfile> onProfileChanged;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenTitle('حسابي'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('رقم الموبايل', style: mutedStyle),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  profile.phone,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 20),
              NameForm(
                initialName: profile.fullName,
                buttonLabel: 'احفظ الاسم',
                save: api.updateName,
                onSaved: (updated) {
                  onProfileChanged(updated);
                  showMessage(context, 'انحفظ الاسم.');
                },
              ),
              const SizedBox(height: 32),
              OutlinedButton(onPressed: onSignOut, child: const Text('تسجيل خروج')),
            ],
          ),
        ),
      ],
    );
  }
}
