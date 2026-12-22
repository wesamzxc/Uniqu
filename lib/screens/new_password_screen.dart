import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/account_layout.dart';
import '../widgets/password_field.dart';
import 'account_success.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});
  @override
  State<NewPasswordScreen> createState() => _NewPasswordState();
}

class _NewPasswordState extends State<NewPasswordScreen> {
  final form = GlobalKey<FormState>();
  final current = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    current.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (_busy || !form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await BackendScope.of(context)
          .changePassword(current.text, password.text);
      if (mounted) showAccountSuccess(context, 'تم تعديل كلمة المرور');
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'تعذّر تعديل كلمة المرور. تحقق من كلمة المرور الحالية وحاول مجددًا.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
          const FieldLabel('كلمة المرور الحالية'),
          PasswordField(
            controller: current,
            decoration: accountInput(context, 'أدخل كلمة المرور الحالية'),
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').isEmpty ? 'أدخل كلمة المرور الحالية' : null,
          ),
          const SizedBox(height: 24),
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
          if (_error != null) Text(_error!),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            AccountButton(
              'حفظ كلمة المرور',
              save,
              icon: Icons.lock_outline_rounded,
            ),
        ],
      ),
    ),
  );
}
