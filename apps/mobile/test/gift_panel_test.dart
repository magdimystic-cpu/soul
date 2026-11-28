import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soul/core/constants/countries.dart';
import 'package:soul/core/localization/l10n.dart';
import 'package:soul/core/theme/soul_theme.dart';
import 'package:soul/features/gifts/data/demo_gift_catalog.dart';
import 'package:soul/features/gifts/domain/gift.dart';
import 'package:soul/features/gifts/domain/gift_send.dart';
import 'package:soul/features/gifts/domain/wealth_levels.dart';
import 'package:soul/features/gifts/presentation/gift_sheet.dart';

void main() {
  group('gift catalog tabs', () {
    test('every tab except custom has gifts, and codes are unique', () async {
      final gifts = await const DemoGiftCatalogRepository().fetchCatalog();
      for (final category in GiftCategory.values.where((c) => c != GiftCategory.custom)) {
        expect(gifts.where((g) => g.category == category), isNotEmpty, reason: category.name);
      }
      expect(gifts.map((g) => g.code).toSet().length, gifts.length);
      expect(gifts.length, greaterThanOrEqualTo(100));
    });

    test('privilege gifts need VIP, props are timed, every country has a flag gift', () async {
      final gifts = await const DemoGiftCatalogRepository().fetchCatalog();
      expect(gifts.where((g) => g.category == GiftCategory.privilege).every((g) => g.requiredVip > 0), isTrue);
      expect(gifts.where((g) => g.category == GiftCategory.props).every((g) => (g.durationDays ?? 0) > 0), isTrue);
      final flagCountries = gifts.where((g) => g.code.startsWith('flag_')).map((g) => g.countryCode).toSet();
      expect(flagCountries, Countries.all.map((c) => c.isoCode).toSet());
    });
  });

  test('cost = price × quantity × recipients', () {
    expect(GiftSendRequest.totalCost(99, 7, 3), 2079);
    expect(GiftSendRequest.totalCost(1, 1, 1), 1);
  });

  group('WealthLevels', () {
    test('levels follow 1000 · n²', () {
      expect(WealthLevels.levelFor(0), 0);
      expect(WealthLevels.levelFor(999), 0);
      expect(WealthLevels.levelFor(1000), 1);
      expect(WealthLevels.levelFor(3999), 1);
      expect(WealthLevels.levelFor(4000), 2);
      expect(WealthLevels.levelFor(100000), 10);
    });

    test('progress and remaining', () {
      expect(WealthLevels.remaining(800), 200);
      expect(WealthLevels.progress(500), closeTo(0.5, 1e-9));
      expect(WealthLevels.progress(1000), 0);
    });
  });

  testWidgets('panel sends the picked gift with quantity to the chosen seat', (tester) async {
    GiftSendRequest? sent;
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: SoulTheme.dark(arabic: false),
          locale: SoulLocales.english,
          supportedLocales: SoulLocales.supported,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showGiftSheet(
                  context,
                  recipients: const [
                    GiftRecipient(id: 'a', displayName: 'Nour', seat: 1),
                    GiftRecipient(id: 'b', displayName: 'Sami', seat: 2),
                  ],
                  roomAudienceCount: 40,
                  onSend: (request) => sent = request,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 300)); // demo wallet latency
    await tester.pumpAndSettle();
    expect(find.byType(GiftPanel), findsOneWidget);

    // Tabs are all there.
    for (final label in ['Gifts', 'Privilege', 'Custom', 'Relationship', 'Props', 'Countries']) {
      expect(find.widgetWithText(Tab, label), findsOneWidget);
    }

    // Nothing picked yet → no send.
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(sent, isNull);
    expect(find.text('Pick a gift first.'), findsOneWidget);

    await tester.tap(find.text('Rose'));
    await tester.tap(find.text('7'));
    await tester.pump();
    expect(find.textContaining('coins to Lv.1'), findsOneWidget);

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(sent, isNotNull);
    expect(sent!.gift.code, 'rose');
    expect(sent!.quantity, 7);
    expect(sent!.recipients.single.id, 'a');
    expect(sent!.totalCoins, 7);
    expect(find.byType(GiftPanel), findsNothing); // sheet closed after sending
  });
}
