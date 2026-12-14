import 'package:flutter/material.dart';

import '../data/marketplace_backend.dart';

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
const verifyEmailRoute = '/verify-email';

String accountRoute(StudentAccount? account) {
  if (account == null) return loginRoute;
  return account.verified ? marketRoute : verifyEmailRoute;
}

void accountHome(BuildContext context) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    accountRoute(BackendScope.maybeOf(context)?.account),
    (_) => false,
  );
}
