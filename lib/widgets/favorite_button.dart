import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/pitch_api.dart';
import '../theme.dart';
import 'async_view.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.api,
    required this.fieldId,
    required this.initialValue,
  });

  final PitchApi api;
  final int fieldId;
  final bool initialValue;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _favorite = widget.initialValue;
  bool _saving = false;

  @override
  void didUpdateWidget(FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_saving) _favorite = widget.initialValue;
  }

  Future<void> _toggle() async {
    final wanted = !_favorite;
    setState(() {
      _favorite = wanted;
      _saving = true;
    });
    try {
      await widget.api.setFavorite(widget.fieldId, favorite: wanted);
    } catch (error) {
      if (!mounted) return;
      setState(() => _favorite = !wanted);
      showMessage(context, errorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _saving ? null : _toggle,
      tooltip: _favorite ? 'شيل من المفضلة' : 'ضيف للمفضلة',
      icon: Icon(
        _favorite ? Icons.favorite : Icons.favorite_border,
        color: _favorite ? AppColors.danger : AppColors.muted,
      ),
    );
  }
}
