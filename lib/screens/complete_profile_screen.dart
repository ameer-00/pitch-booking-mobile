import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/name_form.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key, required this.api, required this.onSaved});

  final PitchApi api;
  final ValueChanged<UserProfile> onSaved;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
          children: [
            Text('شو اسمك؟', style: displayStyle(30)),
            const SizedBox(height: 6),
            const Text(
              'بيظهر لصاحب الملعب لما تسجّل بلعبة.',
              style: TextStyle(fontSize: 15, height: 1.7, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            NameForm(
              buttonLabel: 'احفظ وشوف الألعاب',
              save: api.createProfile,
              onSaved: onSaved,
            ),
          ],
        ),
      ),
    );
  }
}
