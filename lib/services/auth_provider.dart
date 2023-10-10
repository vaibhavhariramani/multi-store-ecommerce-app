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
    print("fetching User details");
    auth.authStateChanges().listen((event) => {user = event});
    print("fetching completed");
  }

  static getRegion() async {
    print("fetching user region");
    User? user = await FirebaseAuth.instance.currentUser;
    print(user);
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
