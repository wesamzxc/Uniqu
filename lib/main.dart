import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/app_routes.dart';
import 'core/appearance.dart';
import 'core/scroll_behavior.dart';
import 'data/firebase_marketplace.dart';
import 'data/marketplace_backend.dart';
import 'firebase_options.dart';
import 'models/market_listing.dart';
import 'screens/account_info.dart';
import 'screens/add_listing.dart';
import 'screens/edit_listing.dart';
import 'screens/verify_email.dart';
import 'screens/forget_password.dart';
import 'screens/home_page.dart';
import 'screens/listing_details.dart';
import 'screens/login_screen.dart';
import 'screens/my_listings.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;
  await auth.setLanguageCode('ar');
  await auth.authStateChanges().first;
  runApp(
    MainApp(
      backend: FirebaseMarketplace(
        auth,
        FirebaseFirestore.instance,
        FirebaseStorage.instance,
      ),
      showSplash: true,
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, required this.backend, this.showSplash = false});
  final MarketplaceBackend backend;
  final bool showSplash;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool dark = false;
  late final String startRoute = accountRoute(widget.backend.account);

  Widget _protected(WidgetBuilder builder, BuildContext context) {
    final account = widget.backend.account;
    if (account == null) return const LoginScreen();
    if (!account.verified) return const VerifyEmail();
    return builder(context);
  }

  @override
  Widget build(BuildContext context) {
    return BackendScope(
      backend: widget.backend,
      child: Appearance(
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
          initialRoute: startRoute,
          onGenerateInitialRoutes: (route) => [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: route),
              builder: (context) => switch (route) {
                marketRoute => const HomePage(),
                verifyEmailRoute => const VerifyEmail(),
                _ => const LoginScreen(),
              },
            ),
          ],
          routes: {
            loginRoute: (_) => const LoginScreen(),
            registerRoute: (_) => const RegisterScreen(),
            forgotPasswordRoute: (_) => const ForgetPassword(),
            verifyEmailRoute: (context) => VerifyEmail(
              sendOnOpen: ModalRoute.of(context)?.settings.arguments == true,
            ),
            profileRoute: (context) =>
                _protected((_) => const ProfileScreen(), context),
            marketRoute: (context) =>
                _protected((_) => const HomePage(), context),
            listingDetailsRoute: (context) {
              final listing = ModalRoute.of(context)?.settings.arguments;
              return ListingDetails(
                listing: listing is MarketListing ? listing : null,
              );
            },
            myListingsRoute: (context) =>
                _protected((_) => const MyListings(), context),
            addListingRoute: (context) =>
                _protected((_) => const AddListing(), context),
            editListingRoute: (context) => _protected((context) {
              final listing = ModalRoute.of(context)?.settings.arguments;
              return EditListing(
                listing: listing is MarketListing ? listing : null,
              );
            }, context),
            aboutRoute: (_) => const AccountInfo(),
            privacyRoute: (_) => const AccountInfo(privacy: true),
          },
        ),
      ),
    );
  }
}
