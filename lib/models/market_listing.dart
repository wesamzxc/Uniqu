import 'package:flutter/material.dart';

/// Listing data shared by the marketplace card and its details page.
class MarketListing {
  const MarketListing(
    this.title,
    this.price,
    this.branch,
    this.category,
    this.placeholder, {
    this.detailTitle,
    this.description = '',
    this.pickupLocation = '',
    this.sellerName = '',
    this.sellerUniversity = '',
    this.sellerPhone = '',
    this.imageUrls = const [],
    this.imagePaths = const [],
    this.id = '',
    this.revision = 0,
  });

  final String id;
  final int revision;
  final String title;
  final String price;
  final String branch;
  final String category;
  final IconData placeholder;
  final String? detailTitle;
  final String description;
  final String pickupLocation;
  final String sellerName;
  final String sellerUniversity;
  final String sellerPhone;
  final List<String> imageUrls;
  final List<String> imagePaths;
}

String listingPrice(double value) =>
    '${value.toString().replaceFirst(RegExp(r'\.0$'), '')} ريال';
