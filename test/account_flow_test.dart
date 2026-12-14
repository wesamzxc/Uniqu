import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/models/demo_accounts.dart';
import 'package:uniqu/screens/home_page.dart';
import 'package:uniqu/screens/verification_code.dart';
import 'package:uniqu/screens/verification_code_for_password.dart';

void main() {
  const mail = 's440000000@st.uqu.edu.sa';
  setUp(() {
    DemoAccounts.current = null;
    DemoAccounts.students[mail] = DemoStudent(
      mail,
      'أحمد محمد الحربي',
      'campus1234',
      '0551234567',
    );
  });
  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target.last);
    await tester.tap(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester t) async {
    await t.pumpWidget(const MainApp());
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
      expect(DemoAccounts.current, isNotNull);
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('نعم'));
      expect(DemoAccounts.current, isNull);
      expect(
        find.widgetWithText(ElevatedButton, 'تسجيل الدخول'),
        findsOneWidget,
      );
      expect(testerNavigator(t).canPop(), isFalse);
    },
  );
  testWidgets(
    'Recovery code leads to the shared password form and enforces the rules',
    (t) async {
      await t.pumpWidget(const MainApp());
      testerNavigator(t).push(
        MaterialPageRoute<void>(
          builder: (_) => const VerificationCodeForPassword(email: mail),
        ),
      );
      await t.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await t.enterText(find.byType(TextField).at(i), DemoAccounts.code[i]);
      }
      await tap(t, find.text('التحقق من الرمز'));
      await t.enterText(find.byType(TextFormField).first, 'abc');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('كلمة المرور لا تحقق الشروط'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).first, 'Student123');
      await t.enterText(find.byType(TextFormField).last, 'other123');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('كلمة المرور غير متطابقة'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).last, 'Student123');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('تم تعديل كلمة المرور'), findsOneWidget);
      await tap(t, find.text('تسجيل الدخول'));
      expect(DemoAccounts.signIn(mail, 'campus1234'), isFalse);
      expect(DemoAccounts.signIn(mail, 'Student123'), isTrue);
    },
  );

  testWidgets('Registration rejects invalid codes and opens the new profile', (
    tester,
  ) async {
    const newEmail = 's440000002@st.uqu.edu.sa';
    addTearDown(() {
      DemoAccounts.students.remove(newEmail);
      DemoAccounts.current = null;
    });
    await tester.pumpWidget(const MainApp());
    testerNavigator(tester).push(
      MaterialPageRoute<void>(
        builder: (_) => const VerificationCode(
          email: newEmail,
          name: 'طالب جديد',
          password: 'Student123',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '1');
    await tap(tester, find.text('تأكيد ودخول'));
    expect(find.text('رمز التحقق خاطئ'), findsOneWidget);
    expect(DemoAccounts.find(newEmail), isNull);

    await tap(tester, find.text('إعادة إرسال الرمز'));
    expect(find.text('رمز التحقق خاطئ'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );

    for (var i = 0; i < DemoAccounts.code.length; i++) {
      await tester.enterText(
        find.byType(TextField).at(i),
        DemoAccounts.code[i],
      );
    }
    await tap(tester, find.text('تأكيد ودخول'));
    expect(find.byType(HomePage), findsOneWidget);
    await tap(tester, find.byTooltip('فتح القائمة'));
    await tap(tester, find.text('حسابي'));
    expect(find.text('طالب جديد'), findsOneWidget);
    expect(find.text(newEmail), findsOneWidget);
  });
}

NavigatorState testerNavigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);
