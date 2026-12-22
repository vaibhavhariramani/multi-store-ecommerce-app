import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_ecommerce_app/services/account_deletion.dart';

void main() {
  group('AccountDeletion.deleteUserData', () {
    test('removes the profile, addresses and favourites, and keeps orders', () async {
      final FakeFirebaseFirestore db = FakeFirebaseFirestore();
      await db.collection('Users').doc('u1').set({'fullName': 'Asha'});
      await db.collection('Users').doc('u1').collection('Addresses').add({'line': 'MI Road'});
      await db.collection('Users').doc('u1').collection('Addresses').add({'line': 'C-Scheme'});
      await db.collection('Users').doc('u1').collection('Favorites').doc('s1').set({'name': 'Shop'});
      await db.collection('Users').doc('u2').set({'fullName': 'Other'});
      await db.collection('Users').doc('u2').collection('Addresses').add({'line': 'Elsewhere'});
      await db.collection('OnlineOrders').doc('o1').set({'customerUid': 'u1'});

      await AccountDeletion(db).deleteUserData('u1');

      expect((await db.collection('Users').doc('u1').get()).exists, isFalse);
      expect((await db.collection('Users').doc('u1').collection('Addresses').get()).docs, isEmpty);
      expect((await db.collection('Users').doc('u1').collection('Favorites').get()).docs, isEmpty);
      // Other customers and placed orders are untouched.
      expect((await db.collection('Users').doc('u2').get()).exists, isTrue);
      expect((await db.collection('Users').doc('u2').collection('Addresses').get()).docs, hasLength(1));
      expect((await db.collection('OnlineOrders').doc('o1').get()).exists, isTrue);
    });

    test('works for a user with no stored data', () async {
      final FakeFirebaseFirestore db = FakeFirebaseFirestore();
      await AccountDeletion(db).deleteUserData('nobody');
      expect((await db.collection('Users').doc('nobody').get()).exists, isFalse);
    });
  });

  group('AccountDeletion.signedInRecently', () {
    final DateTime now = DateTime(2026, 12, 22, 12);

    test('accepts a sign-in within the last five minutes', () {
      expect(AccountDeletion.signedInRecently(now.subtract(const Duration(minutes: 2)), now: now), isTrue);
    });

    test('rejects an older or unknown sign-in', () {
      expect(AccountDeletion.signedInRecently(now.subtract(const Duration(minutes: 10)), now: now), isFalse);
      expect(AccountDeletion.signedInRecently(null, now: now), isFalse);
    });
  });
}
