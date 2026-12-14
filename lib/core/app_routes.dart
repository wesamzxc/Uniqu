import 'package:flutter/material.dart';

import '../models/demo_accounts.dart';

const loginRoute = '/';
const profileRoute = '/account';
const aboutRoute = '/account/about';
const privacyRoute = '/account/privacy';
const marketRoute = '/market';
const myListingsRoute = '/listings';
const addListingRoute = '/listings/add';
const editListingRoute = '/listings/edit';
const listingDetailsRoute = '/market/listing';
const registerRoute = '/register';
const forgotPasswordRoute = '/forgot-password';

void accountHome(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    DemoAccounts.current == null ? loginRoute : marketRoute,
    (_) => false,
  );
}
