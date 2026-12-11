import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'demo_accounts.dart';

const accountBackground = Color(0xFFF4F7F0);
const brand = Color(0xFF244834);
const muted = Color(0xFF536454);
const primary = Color(0xFF384638);
const paper = Color(0xFFFFFDF8);
const danger = Color(0xFFA33930);
const edge = Color(0xFFD2DBCD);
const profileRoute = '/account';
const aboutRoute = '/account/about';
const privacyRoute = '/account/privacy';

void accountHome(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    DemoAccounts.current == null ? '/' : profileRoute,
    (_) => false,
  );
}

Future<void> confirmLogout(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialog) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: paper,
        constraints: const BoxConstraints(maxWidth: 330),
        actionsAlignment: MainAxisAlignment.center,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'هل تريد تسجيل الخروج؟',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'UniquTajawal',
            color: brand,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(100, 46)),
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('إلغاء', style: TextStyle(color: brand)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: danger,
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
    DemoAccounts.current = null;
    accountHome(context);
  }
}

class AccountLayout extends StatelessWidget {
  const AccountLayout({
    super.key,
    required this.child,
    this.menu = false,
    this.scroll = true,
  });
  final Widget child;
  final bool menu;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.settings.name;
    return Theme(
      data: ThemeData(
        fontFamily: 'UniquTajawal',
        colorScheme: ColorScheme.fromSeed(seedColor: brand),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: accountBackground,
          drawer: menu
              ? Drawer(
                  backgroundColor: accountBackground,
                  width: 220,
                  child: SafeArea(
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Uniqu',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: brand,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            children: [
                              for (final entry in {
                                profileRoute: 'الملف الشخصي',
                                aboutRoute: 'عن Uniqu والأسئلة الشائعة',
                                privacyRoute: 'الشروط وسياسة الخصوصية',
                              }.entries)
                                ListTile(
                                  title: Text(entry.value),
                                  selected: entry.key == route,
                                  trailing: const Icon(Icons.chevron_left),
                                  onTap: () {
                                    final navigator = Navigator.of(context);
                                    navigator.pop();
                                    if (entry.key == route) return;
                                    if (entry.key == profileRoute) {
                                      accountHome(context);
                                    } else {
                                      navigator.pushNamed(entry.key);
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                        ListTile(
                          textColor: danger,
                          iconColor: danger,
                          leading: const Icon(Icons.logout),
                          title: const Text('تسجيل الخروج'),
                          onTap: () => confirmLogout(context),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (menu)
                          Builder(
                            builder: (ctx) => IconButton.filledTonal(
                              tooltip: 'فتح القائمة',
                              onPressed: () => Scaffold.of(ctx).openDrawer(),
                              icon: const Icon(Icons.menu, color: brand),
                            ),
                          )
                        else if (Navigator.canPop(context))
                          IconButton(
                            tooltip: 'رجوع',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_forward, color: brand),
                          )
                        else
                          const SizedBox(width: 48),
                        TextButton(
                          onPressed: () => accountHome(context),
                          child: const Text(
                            'Uniqu',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: brand,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(height: 1, color: edge),
                  ),
                  Expanded(
                    child: scroll
                        ? ListView(
                            padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                            children: [child],
                          )
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                            child: child,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: brand,
          fontSize: 29,
          fontWeight: FontWeight.bold,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(
          subtitle!,
          style: const TextStyle(color: muted, fontSize: 16, height: 1.5),
        ),
      ],
    ],
  );
}

class AccountButton extends StatelessWidget {
  const AccountButton(this.label, this.pressed, {super.key});
  final String label;
  final VoidCallback pressed;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: pressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );
}

InputDecoration accountInput(String hint, {Widget? suffix}) => InputDecoration(
  hintText: hint,
  suffixIcon: suffix,
  filled: true,
  fillColor: paper,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: brand),
  ),
);

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      label,
      style: const TextStyle(color: muted, fontWeight: FontWeight.bold),
    ),
  );
}
