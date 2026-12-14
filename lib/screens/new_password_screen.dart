import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../models/demo_accounts.dart';
import '../widgets/account_layout.dart';
import '../widgets/password_field.dart';
import 'account_success.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen(this.student, {super.key});
  final DemoStudent student;
  @override
  State<NewPasswordScreen> createState() => _NewPasswordState();
}

class _NewPasswordState extends State<NewPasswordScreen> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  final confirm = TextEditingController();
  @override
  void dispose() {
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) return;
    widget.student.password = password.text;
    showAccountSuccess(context, 'تم تعديل كلمة المرور');
  }

  Widget passwordField(bool first) {
    return PasswordField(
      controller: first ? password : confirm,
      textInputAction: first ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: first ? null : (_) => save(),
      decoration: accountInput(
        context,
        first ? 'أدخل كلمة المرور الجديدة' : 'أعد إدخال كلمة المرور',
      ),
      validator: (v) {
        if (v == null || v.isEmpty) {
          return first ? 'أدخل كلمة المرور الجديدة' : 'أعد إدخال كلمة المرور';
        }
        if (first && (v.length < 8 || !RegExp(r'[0-9]').hasMatch(v))) {
          return 'كلمة المرور لا تحقق الشروط';
        }
        if (!first && v != password.text) return 'كلمة المرور غير متطابقة';
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) => AccountLayout(
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            'كلمة مرور جديدة',
            subtitle: 'اختر كلمة مرور لحسابك ثم اكتبها مرة ثانية للتأكيد.',
          ),
          const SizedBox(height: 40),
          const FieldLabel('كلمة المرور الجديدة'),
          passwordField(true),
          Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '8 أحرف على الأقل، تتضمن رقمًا.',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const FieldLabel('تأكيد كلمة المرور'),
          passwordField(false),
          const SizedBox(height: 38),
          AccountButton('حفظ كلمة المرور', save),
        ],
      ),
    ),
  );
}
