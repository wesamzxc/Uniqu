import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'account/account_screens.dart';
import 'account/account_info.dart';
import 'account/demo_accounts.dart';
import 'screens/LoginScreen.dart';
import 'screens/RegisterScreen.dart';
import 'screens/ForgetPassword.dart';
import 'screens/add_listing.dart';
import 'screens/edit_a_listing.dart';
import 'screens/homepage.dart';
import 'screens/my_listings.dart';
import 'models/market_listing.dart';
import 'screens/listing_details.dart';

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

      initialRoute: DemoAccounts.current == null ? loginRoute : profileRoute,
      routes: {
        loginRoute: (_) => const LoginScreen(),
        registerRoute: (_) => const RegisterScreen(),
        forgotPasswordRoute: (_) => const ForgetPassword(),
        profileRoute: (_) => DemoAccounts.current == null
            ? const LoginScreen()
            : const ProfileScreen(),
        marketRoute: (_) => const HomePage(),
        listingDetailsRoute: (context) {
          final listing = ModalRoute.of(context)?.settings.arguments;
          return ListingDetails(
            listing: listing is MarketListing ? listing : null,
          );
        },
        myListingsRoute: (_) => const MyListings(),
        addListingRoute: (_) => const AddListing(),
        editListingRoute: (_) => const EditListing(),
        aboutRoute: (_) => const AccountInfo(),
        privacyRoute: (_) => const AccountInfo(privacy: true),
      },
    );
  }
}
