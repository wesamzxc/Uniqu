import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/account_layout.dart';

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
                CircleAvatar(
                  radius: 44,
                  backgroundColor: context.colors.surfaceContainerHighest,
                  child: Icon(Icons.check, color: context.heading, size: 40),
                ),
                const SizedBox(height: 24),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.heading,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        AccountButton(
          BackendScope.maybeOf(context)?.account == null
              ? 'تسجيل الدخول'
              : 'الصفحة الرئيسية',
          () => accountHome(context),
          icon: BackendScope.maybeOf(context)?.account == null
              ? Icons.login_rounded
              : Icons.home_outlined,
        ),
      ],
    ),
  );
}
