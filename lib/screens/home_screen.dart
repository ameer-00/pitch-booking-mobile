import 'package:flutter/material.dart';

import '../api/pitch_api.dart';
import '../models/models.dart';
import 'account_screen.dart';
import 'fields_screen.dart';
import 'games_screen.dart';
import 'my_games_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Only the open tab is built, so each visit shows fresh data.
      body: SafeArea(
        child: switch (_tab) {
          0 => GamesScreen(api: widget.api),
          1 => FieldsScreen(api: widget.api),
          2 => MyGamesScreen(api: widget.api),
          _ => AccountScreen(
              api: widget.api,
              profile: widget.profile,
              onProfileChanged: widget.onProfileChanged,
              onSignOut: widget.onSignOut,
            ),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sports_soccer), label: 'الألعاب'),
          NavigationDestination(icon: Icon(Icons.stadium_outlined), label: 'الملاعب'),
          NavigationDestination(icon: Icon(Icons.event_available), label: 'ألعابي'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}
