import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/account/account_screens.dart';
import 'package:uniqu/account/demo_accounts.dart';

void main() {
  testWidgets('Each eye shows, then masks, only its own password', (
    tester,
  ) async {
    final student = DemoStudent('student@example.com', 'طالب', 'original123');
    await tester.pumpWidget(MaterialApp(home: NewPasswordScreen(student)));
    final inputs = find.byType(EditableText);
    final forms = find.byType(TextFormField);
    await tester.enterText(forms.first, 'Uniqu123');
    await tester.enterText(forms.last, 'Other456');
    for (final field in tester.widgetList<EditableText>(inputs)) {
      expect(field.obscureText, isTrue);
      expect(field.obscuringCharacter, '*');
    }
    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    for (final index in [0, 1]) {
      final button = find.descendant(
        of: forms.at(index),
        matching: find.byType(IconButton),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(inputs.at(index)).obscureText,
        isFalse,
      );
      expect(
        tester.widget<EditableText>(inputs.at(1 - index)).obscureText,
        isTrue,
      );
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    }
    expect(
      tester.widget<EditableText>(inputs.first).controller.text,
      'Uniqu123',
    );
    expect(
      tester.widget<EditableText>(inputs.last).controller.text,
      'Other456',
    );
  });
}
