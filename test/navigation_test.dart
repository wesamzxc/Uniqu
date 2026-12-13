import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:uniqu/account/account_info.dart';
import 'package:uniqu/account/account_screens.dart';
import 'package:uniqu/account/demo_accounts.dart';
import 'package:uniqu/app_routes.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/reusable_widgets/hamburger_menu.dart';
import 'package:uniqu/screens/add_listing.dart';
import 'package:uniqu/screens/edit_a_listing.dart';
import 'package:uniqu/screens/homepage.dart';
import 'package:uniqu/screens/LoginScreen.dart';
import 'package:uniqu/screens/my_listings.dart';

void main() {
  setUp(() {
    DemoAccounts.current = DemoAccounts.students.values.first;
  });
  tearDown(() => DemoAccounts.current = null);

  testWidgets('Every hamburger destination replaces the current screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    for (final (label, screen) in [
      ('حسابي /\nالملف الشخصي', ProfileScreen),
      ('سوق الطلاب', HomePage),
      ('إعلاناتي', MyListings),
      ('عن Uniqu /\nالأسئلة الشائعة', AccountInfo),
      ('الشروط وسياسة\nالخصوصية', AccountInfo),
    ]) {
      navigator.pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(ElevatedButton, label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      expect(find.byType(HamburgerMenu), findsNothing);
      expect(navigator.canPop(), isFalse);
      if (label.startsWith('الشروط')) {
        expect(
          tester.widget<AccountInfo>(find.byType(AccountInfo)).privacy,
          isTrue,
        );
      }
      // Every destination opens the same shared menu, including account pages.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.byType(HamburgerMenu), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
      navigator.pop();
      await tester.pumpAndSettle();
    }

    // The shared menu on account pages can return to the listing flow too.
    await tester.tap(find.byTooltip('فتح القائمة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعلاناتي'));
    await tester.pumpAndSettle();
    expect(find.byType(MyListings), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(DemoAccounts.current, isNotNull);
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();
    expect(DemoAccounts.current, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(navigator.canPop(), isFalse);
  });

  testWidgets(
    'Listing forms use registered routes and Back returns to listings',
    (tester) async {
      await tester.pumpWidget(const MainApp());
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      navigator.pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
      await tester.pumpAndSettle();
      for (final (route, screen) in [
        (addListingRoute, AddListing),
        (editListingRoute, EditListing),
      ]) {
        navigator.pushNamed(route);
        await tester.pumpAndSettle();
        expect(find.byType(screen), findsOneWidget);
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.byType(MyListings), findsOneWidget);
      }
    },
  );

  testWidgets('Signed-out profile navigation opens login without crashing', (
    tester,
  ) async {
    DemoAccounts.current = null;
    await tester.pumpWidget(const MainApp());
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushNamed(profileRoute);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
