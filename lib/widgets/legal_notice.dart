import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/url_service.dart';
import '../utils/external_launch.dart';

/// "By continuing, you accept our terms of use and privacy policy." with both
/// documents as tappable links, shown where people sign in or create an
/// account.
class LegalNotice extends StatefulWidget {
  const LegalNotice({super.key});

  @override
  State<LegalNotice> createState() => _LegalNoticeState();
}

class _LegalNoticeState extends State<LegalNotice> {
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _open(UrlService.aboutTermsUrl);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => _open(UrlService.aboutPrivacyUrl);

  void _open(String url) => launchExternalUri(context, Uri.parse(url));

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    final linkStyle = TextStyle(
      color: scheme.primary,
      decoration: TextDecoration.underline,
      decorationColor: scheme.primary,
    );
    final sentence = l10n.legalSignInNotice(
      l10n.legalTermsOfUseLink,
      l10n.legalPrivacyPolicyLink,
    );

    // Translations may put the two links in either order.
    final links =
        [
              (text: l10n.legalTermsOfUseLink, tap: _termsTap),
              (text: l10n.legalPrivacyPolicyLink, tap: _privacyTap),
            ]
            .map(
              (l) =>
                  (start: sentence.indexOf(l.text), text: l.text, tap: l.tap),
            )
            .where((l) => l.start >= 0)
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final link in links) {
      if (link.start < cursor) continue;
      spans
        ..add(TextSpan(text: sentence.substring(cursor, link.start)))
        ..add(
          TextSpan(text: link.text, style: linkStyle, recognizer: link.tap),
        );
      cursor = link.start + link.text.length;
    }
    spans.add(TextSpan(text: sentence.substring(cursor)));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Text.rich(
        TextSpan(style: style, children: spans),
        textAlign: TextAlign.center,
      ),
    );
  }
}
