import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uniqu/data/marketplace_backend.dart';
import 'package:uniqu/models/demo_listings.dart';
import 'package:uniqu/models/listing_input.dart';
import 'package:uniqu/models/market_listing.dart';

class TestBackend extends Fake implements MarketplaceBackend {
  TestBackend({bool signedIn = true, this.showSamples = false}) {
    if (signedIn) {
      account = const StudentAccount('student', studentEmail, verified: true);
    }
  }

  static const studentEmail = 'student@uqu.edu.sa';
  final bool showSamples;
  final listings = <MarketListing>[];
  StudentProfile profile = const StudentProfile(
    name: 'طالب',
    phone: '0551234567',
  );
  bool verified = false;
  int verificationsSent = 0;
  String? resetEmail;

  @override
  StudentAccount? account;

  @override
  Future<void> signIn(String email, String password) async {
    account = StudentAccount('student', email, verified: true);
  }

  @override
  Future<void> register(String email, String password, String name) async {
    profile = StudentProfile(name: name);
    account = StudentAccount('student', email, verified: false);
  }

  @override
  Future<void> sendVerification() async => verificationsSent++;

  @override
  Future<bool> checkVerification() async {
    if (verified) {
      account = StudentAccount(account!.id, account!.email, verified: true);
    }
    return verified;
  }

  @override
  Future<void> sendPasswordReset(String email) async => resetEmail = email;

  @override
  Future<void> signOut() async => account = null;

  @override
  Stream<StudentProfile> watchProfile() => Stream.value(profile);

  @override
  Future<void> saveProfile(String name, String phone) async {
    profile = StudentProfile(name: name, phone: phone);
  }

  @override
  Stream<List<MarketListing>> watchMarket() =>
      Stream.value([...listings, if (showSamples) ...demoListings]);

  @override
  Stream<List<MarketListing>> watchMyListings() => Stream.value(listings);

  @override
  Future<void> createListing(
    ListingInput input,
    String categoryId,
    String phone,
    List<XFile> photos,
  ) async {
    listings.insert(
      0,
      _listing(input, listingCategories[categoryId]!, phone, [
        for (final photo in photos) photo.path,
      ]),
    );
  }

  @override
  Future<void> updateListing(
    MarketListing original,
    ListingInput input,
    List<String> retainedPaths,
    List<XFile> photos,
  ) async {
    listings[listings.indexOf(original)] = _listing(
      input,
      original.category,
      original.sellerPhone,
      [...retainedPaths, for (final photo in photos) photo.path],
    );
  }

  @override
  Future<void> deleteListing(MarketListing listing) async =>
      listings.remove(listing);

  MarketListing _listing(
    ListingInput input,
    String category,
    String phone,
    List<String> images,
  ) => MarketListing(
    input.title,
    listingPrice(input.priceHalalas / 100),
    campusBranches[input.branchId]!,
    category,
    Icons.image_outlined,
    id: 'listing',
    sellerPhone: phone,
    description: input.description,
    pickupLocation: input.pickupLocation,
    imageUrls: images,
    imagePaths: images,
  );
}
