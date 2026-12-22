import 'package:cloud_firestore/cloud_firestore.dart';

/// What happens when a customer deletes their account from the app.
///
/// Deleted: the profile document `Users/{uid}` and everything the app keeps
/// under it (saved addresses and favourite shops), then the sign-in itself.
/// Kept: orders already placed, because the shops that fulfilled them need
/// those records. The privacy policy says so.
class AccountDeletion {
  AccountDeletion(this._firestore);

  final FirebaseFirestore _firestore;

  /// Sub-collections of `Users/{uid}` that belong only to the customer.
  static const List<String> privateSubcollections = <String>[
    'Addresses',
    'Favorites',
  ];

  /// Firebase only lets a user delete their sign-in shortly after signing in.
  static const Duration recentSignInWindow = Duration(minutes: 5);

  /// True when [lastSignIn] is recent enough for Firebase to accept the
  /// delete, so the app never removes the data and then fails on the sign-in.
  static bool signedInRecently(DateTime? lastSignIn, {DateTime? now}) {
    if (lastSignIn == null) return false;
    final DateTime current = now ?? DateTime.now();
    return current.difference(lastSignIn) < recentSignInWindow;
  }

  /// Deletes the customer's own Firestore data. The caller deletes the
  /// Firebase Auth user afterwards.
  Future<void> deleteUserData(String uid) async {
    final DocumentReference<Map<String, dynamic>> userDoc =
        _firestore.collection('Users').doc(uid);
    for (final String name in privateSubcollections) {
      final QuerySnapshot<Map<String, dynamic>> docs =
          await userDoc.collection(name).get();
      // Small collections, but stay under the 500-writes batch limit anyway.
      for (int start = 0; start < docs.docs.length; start += 400) {
        final WriteBatch batch = _firestore.batch();
        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
            in docs.docs.skip(start).take(400)) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }
    await userDoc.delete();
  }
}
