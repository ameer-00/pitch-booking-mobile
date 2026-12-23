import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../theme.dart';

/// Loads data, then shows it, with loading, error and pull-to-refresh handled.
/// Give it a new key to load again from scratch.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;

  /// Must return a scrollable, so that pull-to-refresh works.
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (error) {
      if (!mounted) return;
      if (_data == null) {
        setState(() => _error = error);
      } else {
        showMessage(context, errorMessage(error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return RefreshIndicator(
        onRefresh: _load,
        child: widget.builder(context, data, _load),
      );
    }
    final error = _error;
    if (error != null) {
      return MessageView(
        message: errorMessage(error),
        actionLabel: 'جرّب مرة ثانية',
        onAction: () {
          setState(() => _error = null);
          _load();
        },
      );
    }
    return const LoadingView();
  }
}

/// Explains the wait when the server takes long to answer.
class LoadingView extends StatefulWidget {
  const LoadingView({super.key});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 6), () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (_slow)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('أول تحميل ممكن ياخد دقيقة.', style: mutedStyle),
            ),
        ],
      ),
    );
  }
}

class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
            if (onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// An empty state that can still be pulled to refresh.
class EmptyList extends StatelessWidget {
  const EmptyList({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 96, 32, 32),
      children: [
        Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
      ],
    );
  }
}

/// [bottomMargin] keeps the message clear of buttons at the bottom of a screen.
void showMessage(BuildContext context, String message, {double bottomMargin = 12}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      ),
    );
}
