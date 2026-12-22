import 'package:flutter/material.dart';

import '../data/marketplace_backend.dart';
import '../models/listing_input.dart';
import '../widgets/account_layout.dart';
import 'account_success.dart';
import 'new_password_screen.dart';

class EditProfile extends StatefulWidget {
  const EditProfile(this.student, {super.key});
  final StudentProfile student;
  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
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

  Future<void> save() async {
    if (_busy || !form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await BackendScope.of(context)
          .saveProfile(name.text.trim(), phone.text.replaceAll(' ', ''));
      if (mounted) showAccountSuccess(context, 'تم تعديل بياناتك بنجاح');
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر حفظ البيانات. حاول مجددًا.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
            validator: (v) {
              final value = (v ?? '').trim();
              if (value.isEmpty) return 'أدخل اسم الطالب';
              return value.length > 120 ? 'اسم الطالب طويل جدًا' : null;
            },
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
          if (_error != null) Text(_error!),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            AccountButton('حفظ التعديلات', save, icon: Icons.check_rounded),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const NewPasswordScreen(),
              ),
            ),
            icon: const Icon(Icons.lock_reset_rounded, size: 18),
            label: const Text('تعديل كلمة المرور'),
          ),
        ],
      ),
    ),
  );
}
