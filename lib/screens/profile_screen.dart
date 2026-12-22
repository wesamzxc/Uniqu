import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/account_layout.dart';
import 'delete_account.dart';
import 'edit_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _profile = BackendScope.of(context).watchProfile();

  @override
  Widget build(BuildContext context) => StreamBuilder<StudentProfile>(
    stream: _profile,
    builder: (context, snapshot) {
      if (snapshot.hasData) return _buildProfile(context, snapshot.requireData);
      return AccountLayout(
        menu: true,
        child: Center(
          child: snapshot.hasError
              ? const Text('تعذّر تحميل الملف الشخصي.')
              : const CircularProgressIndicator(),
        ),
      );
    },
  );

  Widget _buildProfile(BuildContext context, StudentProfile student) {
    final fields = {
      'اسم الطالب': student.name,
      'البريد الإلكتروني': BackendScope.of(context).account?.email ?? '',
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
                color: context.colors.surface,
                border: Border.all(color: context.colors.outline),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                field.value,
                textDirection:
                    field.key == 'رقم التواصل' && student.phone.isNotEmpty
                    ? TextDirection.ltr
                    : null,
                style: TextStyle(
                  fontFeatures: field.key == 'رقم التواصل'
                      ? const [FontFeature.tabularFigures()]
                      : null,
                  color: context.colors.onSurface,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 27),
          ],
          const SizedBox(height: 12),
          if (!student.deleting)
            AccountButton(
              'تعديل بياناتي',
              () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => EditProfile(student)),
              ),
              sage: true,
              icon: Icons.edit_outlined,
            ),
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const DeleteAccount()),
            ),
            icon: Icon(
              Icons.delete_outline,
              color: context.colors.error,
              size: 18,
            ),
            label: Text(
              'حذف حسابي',
              style: TextStyle(color: context.colors.error),
            ),
          ),
        ],
      ),
    );
  }
}
