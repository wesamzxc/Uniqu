import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../models/listing_input.dart';
import '../models/market_listing.dart';

bool isAllowedEmail(String email) =>
    RegExp(r'^[^\s@]+@uqu\.edu\.sa$').hasMatch(email.trim().toLowerCase());

class StudentAccount {
  const StudentAccount(this.id, this.email, {required this.verified});

  final String id;
  final String email;
  final bool verified;
}

class StudentProfile {
  const StudentProfile({
    required this.name,
    this.phone = '',
    this.deleting = false,
  });

  final String name;
  final String phone;
  final bool deleting;
}

class MarketplaceFailure implements Exception {
  const MarketplaceFailure(this.code);

  final String code;
}

abstract interface class MarketplaceBackend {
  StudentAccount? get account;
  Future<void> register(String email, String password, String name);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
  Future<void> sendVerification();
  Future<bool> checkVerification();
  Future<void> sendPasswordReset(String email);
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<void> reauthenticate(String password);
  Future<void> deleteAccount();
  Stream<StudentProfile> watchProfile();
  Future<void> saveProfile(String name, String phone);
  Stream<List<MarketListing>> watchMarket();
  Stream<List<MarketListing>> watchMyListings();
  Future<void> createListing(
    ListingInput input,
    String categoryId,
    String phone,
    List<XFile> photos,
  );
  Future<void> updateListing(
    MarketListing original,
    ListingInput input,
    List<String> retainedPaths,
    List<XFile> photos,
  );
  Future<void> deleteListing(MarketListing listing);
}

class BackendScope extends InheritedWidget {
  const BackendScope({super.key, required this.backend, required super.child});

  final MarketplaceBackend backend;

  static MarketplaceBackend? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BackendScope>()?.backend;

  static MarketplaceBackend of(BuildContext context) => maybeOf(context)!;

  @override
  bool updateShouldNotify(BackendScope oldWidget) =>
      backend != oldWidget.backend;
}
