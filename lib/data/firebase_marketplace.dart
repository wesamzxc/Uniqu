import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart' show Icons, debugPrint;
import 'package:image_picker/image_picker.dart';

import '../models/listing_input.dart';
import '../models/market_listing.dart';
import 'marketplace_backend.dart';

class FirebaseMarketplace implements MarketplaceBackend {
  FirebaseMarketplace(this._auth, this._db, this._storage);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection('listings');
  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _db.collection('users').doc(uid);
  User get _user =>
      _auth.currentUser ?? (throw const MarketplaceFailure('signed-out'));

  @override
  StudentAccount? get account {
    final user = _auth.currentUser;
    if (user == null) return null;
    final email = user.email ?? '';
    return StudentAccount(
      user.uid,
      email,
      verified: user.emailVerified && isAllowedEmail(email),
    );
  }

  @override
  Future<void> register(String email, String password, String name) async {
    if (!isAllowedEmail(email)) {
      throw const MarketplaceFailure('university-email');
    }
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.updateDisplayName(name);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (!isAllowedEmail(email)) {
      throw const MarketplaceFailure('university-email');
    }
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    if (user.emailVerified) await _ensureProfile(user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendVerification() => _user.sendEmailVerification();

  @override
  Future<bool> checkVerification() async {
    await _user.reload();
    if (account?.verified != true) return false;
    await _user.getIdToken(true);
    await _ensureProfile(_user);
    return true;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  }

  @override
  Future<void> reauthenticate(String password) async {
    final user = _user;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = _user;
    await reauthenticate(currentPassword);
    await user.updatePassword(newPassword);
  }

  Future<StudentProfile> _ensureProfile(User user) async {
    final ref = _profile(user.uid);
    final stored = await ref.get();
    if (stored.exists) return _readProfile(user, stored.data());
    return _db.runTransaction((transaction) async {
      final existing = await transaction.get(ref);
      final profile = _readProfile(user, existing.data());
      if (!existing.exists) {
        transaction.set(ref, {
          'displayName': profile.name,
          'phone': '',
          'deleting': false,
        });
      }
      return profile;
    });
  }

  StudentProfile _readProfile(User user, Map<String, dynamic>? data) =>
      StudentProfile(
        name:
            data?['displayName'] as String? ??
            user.displayName ??
            user.email!.split('@').first,
        phone: data?['phone'] as String? ?? '',
        deleting: data?['deleting'] == true,
      );

  @override
  Stream<StudentProfile> watchProfile() {
    final user = _user;
    return _profile(user.uid)
        .snapshots()
        .map((snapshot) => _readProfile(user, snapshot.data()));
  }

  @override
  Future<void> saveProfile(String name, String phone) async {
    final user = _user;
    await _ensureProfile(user);
    await _profile(user.uid).update({'displayName': name, 'phone': phone});
  }

  @override
  Stream<List<MarketListing>> watchMarket() =>
      _watchListings(_listings.orderBy('createdAt', descending: true));

  @override
  Stream<List<MarketListing>> watchMyListings() => _watchListings(
    _listings
        .where('sellerId', isEqualTo: _user.uid)
        .orderBy('createdAt', descending: true),
  );

  Stream<List<MarketListing>> _watchListings(
    Query<Map<String, dynamic>> query,
  ) => query.snapshots().asyncMap(
    (snapshot) => Future.wait(snapshot.docs.map(_readListing)),
  );

  Future<MarketListing> _readListing(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final data = document.data();
    final paths = List<String>.from(data['imagePaths'] as List? ?? const []);
    final urls = await Future.wait(
      paths.map((path) async {
        try {
          return await _storage.ref(path).getDownloadURL();
        } on FirebaseException catch (error) {
          debugPrint('Could not load listing image: ${error.code}');
          return '';
        }
      }),
    );
    return MarketListing(
      data['title'] as String,
      listingPrice((data['priceHalalas'] as int) / 100),
      campusBranches[data['branchId']] ?? '',
      listingCategories[data['categoryId']] ?? listingCategories['other']!,
      Icons.image_outlined,
      id: document.id,
      revision: data['revision'] as int? ?? 0,
      description: data['description'] as String? ?? '',
      pickupLocation: data['pickupLocation'] as String? ?? '',
      sellerName: data['sellerName'] as String? ?? '',
      sellerPhone: data['contactPhone'] as String? ?? '',
      sellerUniversity: 'جامعة أم القرى',
      imagePaths: paths,
      imageUrls: urls,
    );
  }

  Map<String, Object> _listingFields(ListingInput input) => {
    'title': input.title,
    'priceHalalas': input.priceHalalas,
    'description': input.description,
    'pickupLocation': input.pickupLocation,
    'branchId': input.branchId,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  @override
  Future<void> createListing(
    ListingInput input,
    String categoryId,
    String phone,
    List<XFile> photos,
  ) async {
    final user = _user;
    final profile = await _ensureProfile(user);
    if (profile.deleting) throw const MarketplaceFailure('account-deleting');
    final doc = _listings.doc();
    final uploaded = <String>[];
    try {
      await _uploadPhotos(user.uid, doc.id, photos, uploaded);
      await doc.set({
        ..._listingFields(input),
        'sellerId': user.uid,
        'sellerName': profile.name,
        'categoryId': categoryId,
        'contactPhone': phone,
        'imagePaths': uploaded,
        'revision': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      await _removePhotos(uploaded, bestEffort: true);
      rethrow;
    }
  }

  @override
  Future<void> updateListing(
    MarketListing original,
    ListingInput input,
    List<String> retainedPaths,
    List<XFile> photos,
  ) async {
    final user = _user;
    final doc = _listings.doc(original.id);
    final uploaded = <String>[];
    try {
      await _uploadPhotos(user.uid, doc.id, photos, uploaded);
      await _db.runTransaction((transaction) async {
        final current = (await transaction.get(doc)).data();
        if (current == null ||
            current['sellerId'] != user.uid ||
            current['revision'] != original.revision) {
          throw const MarketplaceFailure('listing-changed');
        }
        transaction.update(doc, {
          ..._listingFields(input),
          'imagePaths': [...retainedPaths, ...uploaded],
          'revision': original.revision + 1,
        });
      });
    } catch (_) {
      await _removePhotos(uploaded, bestEffort: true);
      rethrow;
    }
    await _removePhotos(
      original.imagePaths.where((path) => !retainedPaths.contains(path)),
      bestEffort: true,
    );
  }

  @override
  Future<void> deleteListing(MarketListing listing) async {
    final doc = _listings.doc(listing.id);
    final uid = _user.uid;
    final paths = await _db.runTransaction((transaction) async {
      final current = (await transaction.get(doc)).data();
      if (current == null) return <String>[];
      if (current['sellerId'] != uid) {
        throw const MarketplaceFailure('listing-changed');
      }
      transaction.delete(doc);
      return List<String>.from(current['imagePaths'] as List);
    });
    await _removePhotos(paths, bestEffort: true);
  }

  Future<void> _uploadPhotos(
    String uid,
    String id,
    List<XFile> photos,
    List<String> uploaded,
  ) async {
    for (final photo in photos) {
      final extension = photo.name.toLowerCase().split('.').last;
      final type = switch (extension) {
        'jpeg' || 'jpg' => 'image/jpeg',
        'png' || 'gif' || 'webp' || 'heic' => 'image/$extension',
        _ => photo.mimeType,
      };
      if (type == null ||
          !const {
            'image/jpeg',
            'image/png',
            'image/gif',
            'image/webp',
            'image/heic',
          }.contains(type) ||
          await photo.length() > 8 * 1024 * 1024) {
        throw const MarketplaceFailure('invalid-photo');
      }
      final name = _listings.doc().id;
      final path = 'listing-images/$uid/$id/$name';
      uploaded.add(path);
      try {
        await _storage
            .ref(path)
            .putData(
              await photo.readAsBytes(),
              SettableMetadata(contentType: type),
            );
      } on FirebaseException catch (error) {
        debugPrint('Could not upload listing image: ${error.code}');
        throw const MarketplaceFailure('photo-upload');
      }
    }
  }

  Future<void> _removePhotos(
    Iterable<String> paths, {
    bool bestEffort = false,
  }) async {
    for (final path in paths) {
      try {
        await _storage.ref(path).delete();
      } on FirebaseException catch (error) {
        if (error.code == 'object-not-found') continue;
        if (!bestEffort) rethrow;
        debugPrint('Could not remove listing image: ${error.code}');
      }
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _user;
    final profile = _profile(user.uid);
    await _ensureProfile(user);
    await profile.update({'deleting': true});
    final owned = _listings.where('sellerId', isEqualTo: user.uid);
    while (true) {
      final page = await owned
          .limit(100)
          .get(const GetOptions(source: Source.server));
      if (page.docs.isEmpty) break;
      final batch = _db.batch();
      for (final listing in page.docs) {
        await _removePhotos(
          List<String>.from(listing.data()['imagePaths'] as List),
        );
        batch.delete(listing.reference);
      }
      await batch.commit();
    }
    await profile.delete();
    await user.delete();
  }
}
