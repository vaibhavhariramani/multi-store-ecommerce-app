import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecom/services/auth_provider.dart';
import 'package:ecom/services/data_provider.dart';

class CartCard extends StatelessWidget {
  final DocumentSnapshot snapshot;
  const CartCard({Key? key, required this.snapshot}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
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
                                      MediaQuery.of(context).size.height * 0.18,
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  fit: BoxFit.contain)
                              : Container(
                                  alignment: Alignment.center,
                                  height:
                                      MediaQuery.of(context).size.height * 0.18,
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  child: Icon(
                                      Icons.photo_size_select_actual_outlined)),
                        )),
                    // Positioned(top: 0,child: Container(decoration: BoxDecoration(color: Color(0xff00D3FF),
                    //     boxShadow: [
                    //       BoxShadow(color: Color(0xff000000).withOpacity(0.46),blurRadius: 8)
                    //     ],
                    //     borderRadius: BorderRadius.only(topLeft: Radius.circular(4),bottomRight: Radius.circular(12))),
                    //     padding: EdgeInsets.all(6),
                    //     child: Text('-₹${snapshot.data['offer']} OFF', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16))
                    // ),
                    // )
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
                      padding: const EdgeInsets.only(left: 8, right: 8, top: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text('₹${snapshot['price']}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green)),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 0),
                              child: Text('₹${snapshot['mrp']}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough)),
                            ),
                          ),
                          Expanded(
                            flex: 5,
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
                                                        .toString(),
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
                                                    } catch (e) {}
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
                                                    'price':
                                                        snapshot['selling'],
                                                    'quantity':
                                                        snapshot['quantity'],
                                                    'count': 1,
                                                    'total':
                                                        snapshot['selling'],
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
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 4,
                    )
                  ],
                ))
          ]),
    );
  }
}
