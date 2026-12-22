import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/core/app_routes.dart';
import 'package:uniqu/screens/home_page.dart';
import 'package:uniqu/screens/verify_email.dart';

import 'support/test_backend.dart';

void main() {
  const mail = TestBackend.studentEmail;
  late TestBackend backend;
  setUp(() => backend = TestBackend(signedIn: false));

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target.last);
    await tester.tap(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester t) async {
    await t.pumpWidget(MainApp(backend: backend));
    await t.enterText(find.byType(TextField).at(0), mail);
    await t.enterText(find.byType(TextField).at(1), 'campus1234');
    await tap(t, find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
  }

  testWidgets(
    'Edit profile, navigate to information, cancel then confirm logout',
    (t) async {
      await login(t);
      expect(find.byType(HomePage), findsOneWidget);
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('حسابي'));
      expect(find.text(mail), findsOneWidget);
      await tap(t, find.text('تعديل بياناتي'));
      final contact = find.byType(TextField).last;
      expect(t.widget<TextField>(contact).textDirection, TextDirection.ltr);
      expect(t.widget<TextField>(contact).textAlign, TextAlign.right);
      await t.enterText(contact, '+966 50 874 9959');
      expect(find.text('050 874 9959'), findsOneWidget);
      await t.enterText(
        find.byType(TextFormField).first,
        'عبدالواحد محمد الحربي',
      );
      await tap(t, find.text('حفظ التعديلات'));
      expect(find.text('تم تعديل بياناتك بنجاح'), findsOneWidget);
      await tap(t, find.text('الصفحة الرئيسية'));

      expect(find.byType(HomePage), findsOneWidget);
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('إعلاناتي'));
      await tap(t, find.byIcon(Icons.menu));
      await tap(t, find.text('حسابي'));
      expect(find.text(mail), findsOneWidget);
      expect(find.text('عبدالواحد محمد الحربي'), findsOneWidget);
      for (final item in ['عن التطبيق', 'الشروط والخصوصية']) {
        await tap(t, find.byTooltip('فتح القائمة'));
        await tap(t, find.text(item));
      }
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('إلغاء'));
      expect(backend.account, isNotNull);
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('نعم'));
      expect(backend.account, isNull);
      expect(
        find.widgetWithText(ElevatedButton, 'تسجيل الدخول'),
        findsOneWidget,
      );
      expect(testerNavigator(t).canPop(), isFalse);
    },
  );
  testWidgets('Forgot password requests an email link', (tester) async {
    await tester.pumpWidget(MainApp(backend: backend));
    testerNavigator(tester).pushNamed(forgotPasswordRoute);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), mail);
    await tap(tester, find.text('إرسال رابط الاستعادة'));
    expect(backend.resetEmail, mail);
    expect(find.textContaining('إذا كان البريد مرتبطًا بحساب'), findsOneWidget);
  });

  testWidgets(
    'Registration waits for verification before opening the marketplace',
    (tester) async {
      const mail = 'new-student@uqu.edu.sa';
      await tester.pumpWidget(MainApp(backend: backend));
      testerNavigator(tester).pushNamed(registerRoute);
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      for (final (index, value) in [
        (0, 'طالب جامعي جديد'),
        (1, mail),
        (2, 'Student123'),
        (3, 'Student123'),
      ]) {
        await tester.ensureVisible(fields.at(index));
        await tester.enterText(fields.at(index), value);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap(
        tester,
        find.widgetWithText(ElevatedButton, 'إرسال رابط التحقق'),
      );
      expect(backend.verificationsSent, 1);
      expect(find.byType(VerifyEmail), findsOneWidget);
      expect(find.textContaining('(Junk)'), findsOneWidget);
      await tap(tester, find.text('تحقّقت من بريدي'));
      expect(find.byType(HomePage), findsNothing);
      await tap(tester, find.text('إعادة إرسال الرابط'));
      expect(backend.verificationsSent, 2);

      backend.verified = true;
      await tap(tester, find.text('تحقّقت من بريدي'));
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('لا توجد إعلانات بعد'), findsOneWidget);
      await tap(tester, find.byTooltip('فتح القائمة'));
      await tap(tester, find.text('حسابي'));
      expect(find.text('طالب جامعي جديد'), findsOneWidget);
      expect(find.text(mail), findsOneWidget);
    },
  );
}

NavigatorState testerNavigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);
