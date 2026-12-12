import 'package:flutter/material.dart';

import '../screens/DeleteAccount.dart';
import 'account_layout.dart';
import 'demo_accounts.dart';

void showAccountSuccess(BuildContext context, String message) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute<void>(builder: (_) => AccountSuccess(message)),
    (_) => false,
  );
}

class AccountSuccess extends StatelessWidget {
  const AccountSuccess(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => AccountLayout(
    scroll: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: Color(0xFFE7EDE0),
                  child: Icon(Icons.check, color: brand, size: 40),
                ),
                const SizedBox(height: 24),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: brand,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        AccountButton(
          DemoAccounts.current == null ? 'تسجيل الدخول' : 'الصفحة الرئيسية',
          () => accountHome(context),
        ),
      ],
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final student = DemoAccounts.current!;
    final fields = {
      'اسم الطالب': student.name,
      'البريد الجامعي': student.email,
      'رقم التواصل': student.phone.isEmpty
          ? 'لم يُضف رقم تواصل'
          : student.phone,
    };
    return AccountLayout(
      menu: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            'الملف الشخصي',
            subtitle: 'بيانات حسابك في سوق الطلاب.',
          ),
          const SizedBox(height: 38),
          for (final field in fields.entries) ...[
            FieldLabel(field.key),
            Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              constraints: const BoxConstraints(minHeight: 54),
              decoration: BoxDecoration(
                color: paper,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                field.value,
                style: const TextStyle(color: Color(0xFF242C25), fontSize: 16),
              ),
            ),
            const SizedBox(height: 27),
          ],
          const SizedBox(height: 12),
          AccountButton(
            'تعديل بياناتي',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => EditProfile(student)),
            ),
          ),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const DeleteAccount()),
            ),
            icon: const Icon(Icons.delete_outline, color: danger, size: 18),
            label: const Text('حذف حسابي', style: TextStyle(color: danger)),
          ),
        ],
      ),
    );
  }
}

class EditProfile extends StatefulWidget {
  const EditProfile(this.student, {super.key});
  final DemoStudent student;
  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.student.name);
  late final phone = TextEditingController(text: widget.student.phone);
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) return;
    widget.student.name = name.text.trim();
    widget.student.phone = phone.text.trim();
    showAccountSuccess(context, 'تم تعديل بياناتك بنجاح');
  }

  @override
  Widget build(BuildContext context) => AccountLayout(
    menu: true,
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            'تعديل بياناتي',
            subtitle: 'حدّث اسمك أو رقم التواصل أو كلمة المرور.',
          ),
          const SizedBox(height: 48),
          const FieldLabel('الاسم الثلاثي'),
          TextFormField(
            controller: name,
            decoration: accountInput('أدخل الاسم الثلاثي'),
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'أدخل اسم الطالب' : null,
          ),
          const SizedBox(height: 32),
          const FieldLabel('رقم التواصل'),
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: accountInput('أدخل رقم التواصل'),
            validator: (v) {
              final n = v?.trim() ?? '';
              return n.isEmpty ||
                      RegExp(r'^(05[0-9]{8}|\+9665[0-9]{8})$').hasMatch(n)
                  ? null
                  : 'أدخل رقم جوال سعودي صحيحًا';
            },
          ),
          const SizedBox(height: 56),
          AccountButton('حفظ التعديلات', save),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NewPasswordScreen(widget.student),
              ),
            ),
            child: const Text('تعديل كلمة المرور'),
          ),
        ],
      ),
    ),
  );
}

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
  bool hideFirst = true, hideSecond = true;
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
    final hidden = first ? hideFirst : hideSecond;
    return TextFormField(
      controller: first ? password : confirm,
      obscureText: hidden,
      obscuringCharacter: '*',
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: first ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: first ? null : (_) => save(),
      decoration: accountInput(
        first ? 'أدخل كلمة المرور الجديدة' : 'أعد إدخال كلمة المرور',
        suffix: IconButton(
          tooltip: hidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
          icon: Icon(
            hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: () => setState(() {
            if (first) {
              hideFirst = !hideFirst;
            } else {
              hideSecond = !hideSecond;
            }
          }),
        ),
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
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '٨ أحرف على الأقل، تتضمن رقمًا.',
              style: TextStyle(color: muted, fontSize: 13),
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
