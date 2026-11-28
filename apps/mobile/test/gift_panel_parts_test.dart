import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soul/core/localization/l10n.dart';
import 'package:soul/core/theme/soul_theme.dart';
import 'package:soul/features/gifts/domain/gift.dart';
import 'package:soul/features/gifts/domain/gift_send.dart';
import 'package:soul/features/gifts/presentation/gift_sheet.dart';

/// Each part of the gift panel renders on its own without framework errors
/// (semantics included — tests run with semantics enabled).
Future<void> pumpPart(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: SoulTheme.dark(arabic: false),
        locale: SoulLocales.english,
        supportedLocales: SoulLocales.supported,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: Scaffold(body: child),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

const _gift = Gift(code: 'g', nameAr: 'هدية', nameEn: 'Gift', emoji: '🎁', priceCoins: 99, animated: true);
const _recipients = [
  GiftRecipient(id: 'a', displayName: 'Nour', seat: 1),
  GiftRecipient(id: 'b', displayName: 'Sami', seat: 2),
];

void main() {
  testWidgets('tile', (tester) async {
    await pumpPart(tester, Center(child: SizedBox(width: 90, height: 120, child: GiftTile(gift: _gift, selected: true, locked: false, onTap: () {}))));
  });

  testWidgets('grid of tiles', (tester) async {
    await pumpPart(
      tester,
      GridView.count(
        crossAxisCount: 4,
        childAspectRatio: 0.74,
        children: [for (var i = 0; i < 12; i++) GiftTile(gift: _gift, selected: i == 0, locked: i == 1, onTap: () {})],
      ),
    );
  });

  testWidgets('recipients row', (tester) async {
    await pumpPart(
      tester,
      GiftRecipientsRow(
        recipients: _recipients,
        selectedIds: const {'a'},
        target: GiftTarget.selected,
        onToggle: (_) {},
        onTarget: (_) {},
      ),
    );
  });

  testWidgets('level bar', (tester) async {
    await pumpPart(tester, const GiftLevelBar(points: 800, pendingCoins: 300));
  });

  testWidgets('custom intro', (tester) async {
    await pumpPart(tester, const CustomGiftsIntro());
  });

  testWidgets('bottom bar', (tester) async {
    await pumpPart(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: GiftBottomBar(
          balance: 2450,
          quantity: 7,
          quickQuantities: const [1, 7, 77],
          onQuantity: (_) {},
          onOtherQuantity: () {},
          onTopUp: () {},
          onSend: () {},
        ),
      ),
    );
  });

  testWidgets('whole panel without a sheet', (tester) async {
    await pumpPart(
      tester,
      SizedBox(
        height: 650,
        child: GiftPanel(recipients: _recipients, roomAudienceCount: 10, onSend: (_) {}),
      ),
    );
  });

  testWidgets('framework baseline: tabs + grid inside a bottom sheet', (tester) async {
    await pumpPart(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => SizedBox(
              height: 600,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(isScrollable: true, tabs: [Tab(text: 'A'), Tab(text: 'B')]),
                    Expanded(
                      child: TabBarView(
                        children: [
                          for (var t = 0; t < 2; t++)
                            GridView.count(crossAxisCount: 4, children: [for (var i = 0; i < 8; i++) Text('$t$i')]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.takeException(), isNull);
  });
}
