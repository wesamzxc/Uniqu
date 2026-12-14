import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';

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
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(100, 46)),
            onPressed: () => Navigator.pop(dialog, false),
            child: Text('إلغاء', style: TextStyle(color: context.heading)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA33931),
              minimumSize: const Size(100, 46),
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('نعم'),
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تسجيل الخروج. حاول مجددًا.')),
        );
      }
    }
  }
}
