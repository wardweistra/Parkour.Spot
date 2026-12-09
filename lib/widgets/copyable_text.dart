import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/snackbar_service.dart';

/// Text that copies its full value on long press, like a place name or
/// address in Google Maps.
///
/// On touch platforms (Android and iOS, including mobile browsers) a long
/// press shows an ink highlight, gives haptic feedback, copies [copyValue]
/// (or [text]) and confirms with [copiedMessage]. Word-level selection is
/// traded for this, as in Maps. On desktop the text stays selectable with
/// the mouse instead. Flutter web reports iPads requesting the desktop site
/// as iOS, so they get the touch behaviour.
class CopyableText extends StatelessWidget {
  const CopyableText(
    this.text, {
    super.key,
    required this.copiedMessage,
    this.copyValue,
    this.style,
    this.onTap,
  });

  final String text;

  /// Value to put on the clipboard; defaults to [text].
  final String? copyValue;

  /// Snackbar text shown after copying.
  final String copiedMessage;

  final TextStyle? style;

  /// Optional tap action (kept for callers that already copy on tap).
  final VoidCallback? onTap;

  static bool get _isTouchPlatform =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _copy() async {
    final value = (copyValue ?? text).trim();
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    SnackbarService.showClipboardCopied(copiedMessage);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isTouchPlatform) {
      // Mouse users keep drag-select and the right-click Copy menu; a mouse
      // long press would only fight SelectableText's own gestures.
      return GestureDetector(
        onTap: onTap,
        child: SelectableText(text, style: style),
      );
    }

    final hint = AppLocalizations.of(context)!.copyToClipboardHint;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      onLongPressHint: hint,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: _copy,
          borderRadius: BorderRadius.circular(8),
          highlightColor: colors.primary.withValues(alpha: 0.12),
          splashColor: colors.primary.withValues(alpha: 0.12),
          child: Text(text, style: style),
        ),
      ),
    );
  }
}
