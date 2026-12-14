import 'package:flutter/material.dart';

import 'market_listing.dart';

/// In-memory fixtures for the frontend walkthrough. No credentials are persisted.
class DemoStudent {
  DemoStudent(this.email, this.name, this.password, [this.phone = '']);
  final String email;
  String name;
  String phone;
  String password;
  final listings = <MarketListing>[];
}

class DemoAccounts {
  static const sampleListing = MarketListing(
    'مجموعة أردوينو Uno كاملة',
    '150 ريال',
    'العابدية',
    'المستلزمات',
    Icons.memory_outlined,
    imageUrls: ['assets/images/products/arduino.webp'],
    detailTitle: 'حقيبة Arduino Uno R3 متكاملة للمشاريع',
    description: 'تحتوي على لوحة الأردوينو، أسلاك توصيل، حساسات، ولوحة تجارب (Breadboard).',
    pickupLocation: 'العابدية - كلية الحاسب',
    sellerName: 'أحمد محمد الحربي',
    sellerUniversity: 'جامعة أم القرى',
    sellerPhone: '0551234567',
  );
  static const code = '7072';
  static final students = <String, DemoStudent>{
    's44@st.uqu.edu.sa': DemoStudent(
      's44@st.uqu.edu.sa',
      'أحمد محمد الحربي',
      'campus1234',
      '0551234567',
    )..listings.add(sampleListing),
  };
  static DemoStudent? current;

  static DemoStudent? find(String email) =>
      students[email.trim().toLowerCase()];

  static bool signIn(String email, String password) {
    final student = find(email);
    if (student == null || student.password != password) return false;
    current = student;
    return true;
  }

  static void removeCurrent() {
    students.remove(current?.email.toLowerCase());
    current = null;
  }
}
