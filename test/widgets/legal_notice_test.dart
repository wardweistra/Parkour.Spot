import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkour_spot/l10n/app_localizations.dart';
import 'package:parkour_spot/widgets/legal_notice.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('${locale.languageCode}: notice contains both link texts', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      final terms = l10n.legalTermsOfUseLink;
      final policy = l10n.legalPrivacyPolicyLink;
      final sentence = l10n.legalSignInNotice(terms, policy);
      expect(sentence, contains(terms));
      expect(sentence, contains(policy));
    });
  }

  testWidgets('renders the sentence with two tappable links', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: LegalNotice()),
      ),
    );

    final sentence = l10n.legalSignInNotice(
      l10n.legalTermsOfUseLink,
      l10n.legalPrivacyPolicyLink,
    );
    expect(find.text(sentence, findRichText: true), findsOneWidget);

    final text = tester.widget<RichText>(
      find.text(sentence, findRichText: true),
    );
    final linked = <String>[];
    text.text.visitChildren((span) {
      if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
        linked.add(span.text!);
      }
      return true;
    });
    expect(linked, [l10n.legalTermsOfUseLink, l10n.legalPrivacyPolicyLink]);
  });
}
