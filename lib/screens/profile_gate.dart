import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/pitch_api.dart';
import '../models/models.dart';
import '../widgets/async_view.dart';
import 'complete_profile_screen.dart';
import 'home_screen.dart';

/// Decides what a signed-in person sees: name entry, the app, or a message.
class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key, required this.api, required this.onSignOut});

  final PitchApi api;
  final Future<void> Function() onSignOut;

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  UserProfile? _profile;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await widget.api.getMe();
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error is ApiException ? error : ApiException(errorMessage(error)));
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  void _setProfile(UserProfile profile) => setState(() => _profile = profile);

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile != null) {
      if (!profile.isPlayer) {
        return _SignOutMessage(
          message: 'هاد الحساب مش حساب لاعب. شاشات أصحاب الملاعب لسا قيد التجهيز.',
          onSignOut: widget.onSignOut,
        );
      }
      return HomeScreen(
        api: widget.api,
        profile: profile,
        onProfileChanged: _setProfile,
        onSignOut: widget.onSignOut,
      );
    }

    final error = _error;
    if (error == null) return const Scaffold(body: LoadingView());
    if (error.isProfileMissing) {
      return CompleteProfileScreen(api: widget.api, onSaved: _setProfile);
    }
    return _SignOutMessage(message: error.message, onRetry: _retry, onSignOut: widget.onSignOut);
  }
}

class _SignOutMessage extends StatelessWidget {
  const _SignOutMessage({required this.message, required this.onSignOut, this.onRetry});

  final String message;
  final Future<void> Function() onSignOut;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MessageView(
                message: message,
                actionLabel: 'جرّب مرة ثانية',
                onAction: onRetry,
              ),
            ),
            TextButton(onPressed: onSignOut, child: const Text('تسجيل خروج')),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
