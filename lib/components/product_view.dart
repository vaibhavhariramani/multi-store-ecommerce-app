import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecom/services/auth_provider.dart';
import 'package:ecom/services/data_provider.dart';

class ProductView extends StatelessWidget {
  final DocumentSnapshot snapshot;
  final Function()? onClick;

  ProductView({required this.snapshot, required this.onClick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.only(bottom: 2),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.18,
                    width: MediaQuery.of(context).size.width * 0.3,
                    child: Stack(
                      children: [
                        Positioned(
                            top: 0,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: snapshot['image'] != null &&
                                      snapshot['image'].isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: snapshot['image'],
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.18,
                                      width: MediaQuery.of(context).size.width *
                                          0.3,
                                      fit: BoxFit.contain)
                                  : Container(
                                      alignment: Alignment.center,
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.18,
                                      width: MediaQuery.of(context).size.width *
                                          0.3,
                                      child: Icon(Icons
                                          .photo_size_select_actual_outlined)),
                            )),
                        Positioned(
                          top: 0,
                          child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.green,
                                  boxShadow: [
                                    BoxShadow(
                                        color:
                                            Color(0xff000000).withOpacity(0.46),
                                        blurRadius: 8)
                                  ],
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(4),
                                      bottomRight: Radius.circular(12))),
                              padding: EdgeInsets.all(6),
                              child: Text(
                                  '-₹${snapshot['mrp'] - snapshot['selling']} OFF',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white, fontSize: 16))),
                        )
                      ],
                    ),
                  ),
                ),
                Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(
                            '${snapshot['name']}',
                            style: GoogleFonts.poppins(
                                fontSize: 18.0,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5),
                          ),
                          subtitle: Text(
                            snapshot['description'] ??
                                'Price for ${snapshot['quantity']}',
                            style: GoogleFonts.poppins(fontSize: 14.0),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(4)),
                            padding: EdgeInsets.all(6),
                            child: Text(
                              '${snapshot['quantity']}',
                              style: GoogleFonts.poppins(),
                            ),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 8, right: 8, top: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text('₹${snapshot['selling']}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green)),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text('₹${snapshot['mrp']}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.grey,
                                        decoration:
                                            TextDecoration.lineThrough)),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 100,
                            padding: const EdgeInsets.only(right: 8),
                            child: StreamBuilder<DocumentSnapshot>(
                                stream: dataProvider.cartCheck(snapshot.id),
                                builder: (context, snapshotData) {
                                  if (snapshotData.hasData) {
                                    return snapshotData.data != null
                                        ? Row(
                                            children: [
                                              Expanded(
                                                flex: 4,
                                                child: IconButton(
                                                  padding: EdgeInsets.all(0),
                                                  icon: Icon(
                                                      Icons.remove_circle,
                                                      color: Colors.redAccent,
                                                      size: 35),
                                                  onPressed: () async {
                                                    CollectionReference
                                                        reference =
                                                        FirebaseFirestore
                                                            .instance
                                                            .collection('Users')
                                                            .doc(UserProvider
                                                                .user!.uid)
                                                            .collection('Cart');
                                                    try {
                                                      if (snapshotData
                                                              .data!['count'] >
                                                          1) {
                                                        reference
                                                            .doc(snapshot.id)
                                                            .set(
                                                          {
                                                            'count': snapshotData
                                                                        .data![
                                                                    'count'] -
                                                                1,
                                                            'total': ((snapshotData
                                                                            .data![
                                                                        'count'] -
                                                                    1) *
                                                                snapshotData
                                                                        .data![
                                                                    'price']),
                                                          },
                                                        );
                                                      } else {
                                                        await reference
                                                            .doc(snapshot.id)
                                                            .delete();
                                                      }
                                                    } catch (e) {}
                                                  },
                                                ),
                                              ),
                                              Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    snapshotData.data!['count']
                                                            .toString() ??
                                                        '',
                                                    style: GoogleFonts.poppins(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                        fontSize: 16),
                                                    textAlign: TextAlign.center,
                                                  )),
                                              Expanded(
                                                flex: 4,
                                                child: IconButton(
                                                  padding: EdgeInsets.all(0),
                                                  icon: Icon(
                                                      Icons.add_circle_outlined,
                                                      color: Colors.redAccent,
                                                      size: 35),
                                                  onPressed: () async {
                                                    CollectionReference
                                                        reference =
                                                        FirebaseFirestore
                                                            .instance
                                                            .collection('Users')
                                                            .doc(UserProvider
                                                                .user!.uid)
                                                            .collection('Cart');
                                                    try {
                                                      if (snapshotData
                                                              .data!['count'] <
                                                          5) {
                                                        reference
                                                            .doc(snapshot.id)
                                                            .set(
                                                          {
                                                            'count': snapshotData
                                                                        .data![
                                                                    'count'] +
                                                                1,
                                                            'total': ((snapshotData
                                                                            .data![
                                                                        'count'] +
                                                                    1) *
                                                                snapshotData
                                                                        .data![
                                                                    'price']),
                                                          },
                                                        );
                                                      }
                                                    } catch (e) {
                                                      print(snapshotData
                                                          .data!['price']);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          )
                                        : ElevatedButton(
                                            child: Text('Add',
                                                style: GoogleFonts.poppins(
                                                    color: Colors.white,
                                                    fontSize: 16)),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.redAccent,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                            ),
                                            onPressed: () async {
                                              CollectionReference reference =
                                                  FirebaseFirestore.instance
                                                      .collection('Users')
                                                      .doc(UserProvider
                                                          .user!.uid)
                                                      .collection('Cart');
                                              try {
                                                await reference
                                                    .doc(snapshot.id)
                                                    .set(
                                                  {
                                                    "image": snapshot['image'],
                                                    'name': snapshot['name'],
                                                    'mrp': snapshot['mrp'],
                                                    'wholesale':
                                                        snapshot['wholesale'],
                                                    'price':
                                                        snapshot['selling'],
                                                    'quantity':
                                                        snapshot['quantity'],
                                                    'count': 1,
                                                    'total':
                                                        snapshot['selling'],
                                                    'seller':
                                                        snapshot['seller'],
                                                    'sellerTotal':
                                                        snapshot['wholesale'],
                                                    'product': snapshot.id
                                                  },
                                                );
                                              } catch (e) {}
                                            },
                                          );
                                  }
                                  return ElevatedButton(
                                    child: Text('Add',
                                        style: GoogleFonts.poppins(
                                            color: Colors.white, fontSize: 16)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    onPressed: () {
                                      print(snapshot.data);
                                    },
                                  );
                                }),
                          ),
                        ),
                        SizedBox(
                          height: 4,
                        )
                      ],
                    ))
              ]),
        ),
      ),
      onTap: onClick,
    );
  }
}
