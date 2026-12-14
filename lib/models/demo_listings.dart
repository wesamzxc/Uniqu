import 'package:flutter/material.dart';

import 'market_listing.dart';

// TODO: Load listings and category IDs from the backend.
// These frontend fixtures match the sample items in the Figma export.
const demoListings = [
  MarketListing(
    'كتاب Clean Code',
    '120 ريال',
    'الزاهر',
    'الكتب',
    Icons.menu_book_outlined,
    imageUrls: ['assets/images/products/book.jpg'],
    detailTitle: 'كتاب Clean Code - الطبعة الإنجليزية',
    description: 'كتاب نظيف جداً وبدون أي كتابة أو تحديد داخلي.',
    pickupLocation: 'الزاهر - بوابة 3',
    sellerName: 'نجد احمد المالكي',
    sellerUniversity: 'جامعة أم القرى',
    sellerPhone: '0551234567',
  ),
  MarketListing(
    'حاسبة كاسيو العلمية fx-82MS',
    '60 ريال',
    'العابدية',
    'الأجهزة',
    Icons.calculate_outlined,
    imageUrls: [
      'assets/images/products/casio.webp',
      'assets/images/products/casio_back.webp',
      'assets/images/products/casio_box.webp',
    ],
    detailTitle: 'آلة حاسبة علمية من ماركة كاسيو Casio fx-82MS (الجيل الثاني)',
    description: 'آلة حاسبة علمية من كاسيو، مستعملة بكرتونها الأصلي ولم تستخدم ومعها ملحقاتها.',
    pickupLocation: 'العابدية - المحور الأكاديمي',
    sellerName: 'عبدالواحد عمار',
    sellerUniversity: 'جامعة أم القرى',
    sellerPhone: '0549981224',
  ),
  MarketListing(
    'حاسبة روكو الصغيرة',
    '25 ريال',
    'الزاهر',
    'الأجهزة',
    Icons.calculate_outlined,
    imageUrls: ['assets/images/products/roco.webp'],
    detailTitle: 'آلة حاسبة روكو صغيرة الحجم',
    description: 'بحالة ممتازة وتعمل بشكل سليم، مناسبة للمواد العامة.',
    pickupLocation: 'الزاهر - مبنى السنة التحضيرية',
    sellerName: 'نور علي الحربي',
    sellerUniversity: 'جامعة أم القرى',
    sellerPhone: '0509876543',
  ),
];
