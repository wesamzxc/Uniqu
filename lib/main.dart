import 'package:flutter/material.dart';
import 'screens/homepage.dart';
import 'screens/LoginScreen.dart';
import 'screens/edit_a_listing.dart';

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

      home: EditListing(),
    );
  }
}
