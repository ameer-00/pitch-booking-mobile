import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../models/models.dart';

class NameForm extends StatefulWidget {
  const NameForm({
    super.key,
    required this.buttonLabel,
    required this.save,
    required this.onSaved,
    this.initialName = '',
  });

  final String buttonLabel;
  final String initialName;
  final Future<UserProfile> Function(String name) save;
  final ValueChanged<UserProfile> onSaved;

  @override
  State<NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<NameForm> {
  late final _controller = TextEditingController(text: widget.initialName);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'اكتب اسمك، حرفين على الأقل.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final profile = await widget.save(name);
      if (!mounted) return;
      setState(() => _saving = false);
      widget.onSaved(profile);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('الاسم الكامل', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          enabled: !_saving,
          maxLength: 100,
          autofillHints: const [AutofillHints.name],
          decoration: InputDecoration(counterText: '', errorText: _error, errorMaxLines: 3),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'عم نحفظ...' : widget.buttonLabel),
        ),
      ],
    );
  }
}
