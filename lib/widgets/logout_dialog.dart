import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import 'app_notice.dart';

Future<void> confirmLogout(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialog) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: context.colors.surface,
        constraints: const BoxConstraints(maxWidth: 330),
        actionsAlignment: MainAxisAlignment.center,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'هل تريد تسجيل الخروج؟',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'UniquTajawal',
            color: context.heading,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(100, 46)),
            onPressed: () => Navigator.pop(dialog, false),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: Text('إلغاء', style: TextStyle(color: context.heading)),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA33931),
              minimumSize: const Size(100, 46),
            ),
            onPressed: () => Navigator.pop(dialog, true),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('نعم'),
          ),
        ],
      ),
    ),
  );
  if (yes == true && context.mounted) {
    try {
      await BackendScope.of(context).signOut();
      if (context.mounted) accountHome(context);
    } catch (_) {
      if (context.mounted) {
        showNotice(
          context,
          'تعذّر تسجيل الخروج. حاول مجددًا.',
          kind: NoticeKind.error,
        );
      }
    }
  }
}
