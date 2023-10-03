import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProvider {
  static User? user;
  static List<dynamic>? address;
  static String? pincode;
  static String? name;
  static String? profile;
  static FirebaseAuth auth = FirebaseAuth.instance;

  static getUser() async {
    auth.authStateChanges().listen((event) => {user = event});
  }

  static getRegion() async {
    User user = await FirebaseAuth.instance.currentUser!;
    if (user != null) {
      CollectionReference reference =
          FirebaseFirestore.instance.collection('Users');
      reference.doc(user.uid).get().then((value) {
        name = value['name'];
        address = value['address'];
        pincode = value['pincode'];
        profile = value['profile'];
      }).catchError((onError) {
        print(onError);
      });
    }
  }
}
