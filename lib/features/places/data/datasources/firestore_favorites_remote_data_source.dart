import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/place.dart';

/// Signed-in user's saved countries stored in users/{uid}/favorites.
class FirestoreFavoritesRemoteDataSource {
  FirestoreFavoritesRemoteDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  bool get hasSignedInUser => _auth.currentUser != null;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  Future<List<Place>> getFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return const [];
    final result = await _favorites(user.uid).get();
    return result.docs.map((document) {
      final data = document.data();
      final placeData = data['place'];
      if (placeData is! Map<String, dynamic>) {
        throw const FormatException('Saved country data is invalid.');
      }
      return Place.fromJson(placeData);
    }).toList();
  }

  Future<void> setFavorite(Place place, {required bool isFavorite}) async {
    final user = _auth.currentUser;
    if (user == null)
      throw StateError('A Firebase account is required for favorites.');
    final id = Uri.encodeComponent(place.name);
    final reference = _favorites(user.uid).doc(id);
    if (isFavorite) {
      await reference.set({
        'name': place.name,
        'place': place.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.delete();
    }
  }
}
