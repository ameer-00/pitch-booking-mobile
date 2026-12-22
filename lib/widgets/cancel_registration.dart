import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/pitch_api.dart';
import '../theme.dart';
import 'async_view.dart';

/// Asks first, then cancels. Returns true if the registration was cancelled.
Future<bool> confirmAndCancel(
  BuildContext context,
  PitchApi api,
  int gameId, {
  double messageMargin = 12,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('تلغي تسجيلك؟'),
      content: const Text('مكانك بيصير متاح للاعب ثاني.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('خليني مسجّل'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('إلغاء التسجيل'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  try {
    await api.cancelRegistration(gameId);
    if (context.mounted) showMessage(context, 'انلغى تسجيلك.', bottomMargin: messageMargin);
    return true;
  } catch (error) {
    if (context.mounted) {
      showMessage(context, errorMessage(error), bottomMargin: messageMargin);
    }
    return false;
  }
}
