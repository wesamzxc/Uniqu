import 'package:flutter/material.dart';

import '../models/demo_accounts.dart';
import '../models/listing_input.dart';
import '../widgets/account_layout.dart';
import 'account_success.dart';
import 'new_password_screen.dart';

class EditProfile extends StatefulWidget {
  const EditProfile(this.student, {super.key});
  final DemoStudent student;
  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.student.name);
  late final phone = TextEditingController(
    text: formatPhone(
      localPhone(
        toLatinDigits(widget.student.phone).replaceAll(RegExp(r"\D"), ""),
      ),
    ),
  );
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  void save() {
    if (!form.currentState!.validate()) return;
    widget.student.name = name.text.trim();
    widget.student.phone = phone.text.replaceAll(' ', '');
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
            decoration: accountInput(context, 'أدخل الاسم الثلاثي'),
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'أدخل اسم الطالب' : null,
          ),
          const SizedBox(height: 32),
          const FieldLabel('رقم التواصل'),
          TextFormField(
            controller: phone,
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            inputFormatters: phoneInputFormatters,
            decoration: accountInput(context, 'أدخل رقم التواصل'),
            validator: (v) {
              final n = v?.replaceAll(' ', '') ?? '';
              return n.isEmpty || RegExp(r'^05[0-9]{8}$').hasMatch(n)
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
