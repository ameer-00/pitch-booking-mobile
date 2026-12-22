import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/pitch.dart';

const _authMessages = {
  'invalid-phone-number': 'الرقم مش صحيح. تأكد منه وجرّب مرة ثانية.',
  'invalid-verification-code': 'الكود مش صحيح. تأكد منه وجرّب مرة ثانية.',
  'session-expired': 'انتهت صلاحية الكود. اطلب كود جديد.',
  'too-many-requests': 'طلبت الكود كثير. استنى شوي وجرّب مرة ثانية.',
  'network-request-failed': 'ما في اتصال بالإنترنت.',
};

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  String? _verificationId;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _start() => setState(() {
        _loading = true;
        _error = null;
      });

  void _stop({String? error}) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  String _authError(Object error) =>
      _authMessages[error is FirebaseAuthException ? error.code : null] ??
      'ما زبط الدخول. جرّب مرة ثانية.';

  /// The typed number, or null after telling the person that it is wrong.
  String? _validPhone() {
    final phone = normalizePhone(_phoneController.text);
    if (phone == null) {
      setState(() => _error = 'اكتب رقم موبايل أردني، بيبلّش بـ 077 أو 078 أو 079.');
    }
    return phone;
  }

  Future<void> _signIn(Future<UserCredential> Function() signIn) async {
    try {
      await signIn();
    } catch (error) {
      _stop(error: _authError(error));
    }
  }

  Future<void> _sendCode() async {
    final phone = _validPhone();
    if (phone == null) return;
    _start();
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (credential) =>
            _signIn(() => FirebaseAuth.instance.signInWithCredential(credential)),
        verificationFailed: (error) => _stop(error: _authError(error)),
        codeSent: (verificationId, _) {
          _stop();
          if (mounted) setState(() => _verificationId = verificationId);
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (error) {
      _stop(error: _authError(error));
    }
  }

  Future<void> _verifyCode() async {
    final code = toLatinDigits(_codeController.text.trim());
    if (code.length != 6) {
      setState(() => _error = 'الكود 6 أرقام.');
      return;
    }
    _start();
    await _signIn(
      () => FirebaseAuth.instance.signInWithCredential(
        PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: code),
      ),
    );
  }

  Future<void> _devLogin() async {
    final phone = _validPhone();
    if (phone == null) return;
    _start();
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/dev/token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'secret': devLoginSecret}),
      );
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        _stop(error: '${body['detail']}');
        return;
      }
      await FirebaseAuth.instance.signInWithCustomToken(body['custom_token'] as String);
    } catch (error) {
      _stop(error: '$error');
    }
  }

  void _changePhone() => setState(() {
        _verificationId = null;
        _codeController.clear();
        _error = null;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _verificationId == null ? _phoneStep() : _codeStep(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _phoneStep() => [
        const _FieldLabel('رقم الموبايل'),
        TextField(
          controller: _phoneController,
          enabled: !_loading,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: InputDecoration(
            hintText: '079 000 0000',
            hintTextDirection: TextDirection.ltr,
            errorText: _error,
            errorMaxLines: 3,
          ),
          onSubmitted: (_) => _sendCode(),
        ),
        const SizedBox(height: 8),
        const Text('بنبعتلك رسالة فيها كود من 6 أرقام.', style: mutedStyle),
        const SizedBox(height: 20),
        _SubmitButton(label: 'ابعتلي الكود', loading: _loading, onPressed: _sendCode),
        if (devLoginSecret.isNotEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _loading ? null : _devLogin,
            child: const Text('دخول تجريبي (للتطوير)'),
          ),
        ],
      ];

  List<Widget> _codeStep() => [
        const _FieldLabel('الكود اللي وصلك'),
        TextField(
          controller: _codeController,
          enabled: !_loading,
          autofocus: true,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          autofillHints: const [AutofillHints.oneTimeCode],
          maxLength: 6,
          decoration: InputDecoration(counterText: '', errorText: _error, errorMaxLines: 3),
          onSubmitted: (_) => _verifyCode(),
        ),
        const SizedBox(height: 20),
        _SubmitButton(label: 'ادخل', loading: _loading, onPressed: _verifyCode),
        const SizedBox(height: 8),
        TextButton(onPressed: _loading ? null : _sendCode, child: const Text('ابعت كود جديد')),
        TextButton(onPressed: _loading ? null : _changePhone, child: const Text('غيّر الرقم')),
      ];
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.turf,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 150, width: double.infinity, child: PitchPlaceholder()),
              const SizedBox(height: 12),
              Text('لاقي لعبة الليلة بإربد', style: displayStyle(32, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.label, required this.loading, required this.onPressed});

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
          : Text(label),
    );
  }
}
