import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/app_routes.dart';
import 'core/appearance.dart';
import 'core/scroll_behavior.dart';
import 'models/demo_accounts.dart';
import 'models/market_listing.dart';
import 'screens/account_info.dart';
import 'screens/add_listing.dart';
import 'screens/edit_listing.dart';
import 'screens/forget_password.dart';
import 'screens/home_page.dart';
import 'screens/listing_details.dart';
import 'screens/login_screen.dart';
import 'screens/my_listings.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MainApp(showSplash: true));
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.showSplash = false});
  final bool showSplash;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return Appearance(
      dark: dark,
      change: (value) => setState(() => dark = value),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: const UniquScrollBehavior(),
        theme: appTheme(dark),
        themeAnimationDuration: Duration.zero,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.systemBars,
          child: widget.showSplash ? SplashScreen(child: child!) : child!,
        ),
        initialRoute: DemoAccounts.current == null ? loginRoute : marketRoute,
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
          editListingRoute: (context) => EditListing(
            listing:
                ModalRoute.of(context)?.settings.arguments as MarketListing?,
          ),
          aboutRoute: (_) => const AccountInfo(),
          privacyRoute: (_) => const AccountInfo(privacy: true),
        },
      ),
    );
  }
}
