import 'package:flutter/material.dart';

import 'account/account_layout.dart';
import 'account/account_screens.dart';
import 'account/account_info.dart';
import 'account/demo_accounts.dart';
import 'screens/LoginScreen.dart';
import 'screens/my_listings.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF202020),
      ),

      home: const LoginScreen(),
      routes: {
        profileRoute: (_) => DemoAccounts.current == null
            ? const LoginScreen()
            : const ProfileScreen(),
        listingsRoute: (_) => const MyListings(),
        aboutRoute: (_) => const AccountInfo(),
        privacyRoute: (_) => const AccountInfo(privacy: true),
      },
    );
  }
}
