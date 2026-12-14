import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../models/demo_accounts.dart';
import '../widgets/verification_code_form.dart';

class VerificationCode extends StatelessWidget {
  const VerificationCode({
    super.key,
    this.email = '',
    this.name = '',
    this.password = '',
  });

  final String email;
  final String name;
  final String password;

  bool _verify(BuildContext context, String code) {
    if (code != DemoAccounts.code ||
        password.isEmpty ||
        DemoAccounts.find(email) != null) {
      return false;
    }
    final student = DemoStudent(email.trim(), name, password);
    DemoAccounts.students[student.email.toLowerCase()] = student;
    DemoAccounts.current = student;
    accountHome(context);
    return true;
  }

  @override
  Widget build(BuildContext context) => VerificationCodeForm(
    email: email,
    title: 'تحقّق من بريدك',
    confirmLabel: 'تأكيد ودخول',
    errorMessage: 'رمز التحقق خاطئ',
    onVerify: (code) => _verify(context, code),
  );
}
