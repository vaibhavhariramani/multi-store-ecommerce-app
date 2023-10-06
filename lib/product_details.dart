import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_share/flutter_share.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecom/cart.dart';
import 'package:ecom/services/auth_provider.dart';
import 'package:ecom/services/data_provider.dart';

class ProductDetails extends StatefulWidget {
  final DocumentSnapshot snapshot;
  const ProductDetails({Key? key, required this.snapshot}) : super(key: key);

  @override
  _ProductDetailsState createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  Future<void> _createDynamicLink(bool short) async {
    final DynamicLinkParameters parameters = DynamicLinkParameters(
      uriPrefix: 'https://ecom.page.link',
      link: Uri.parse('https://ecom-demo.page.link/${widget.snapshot['name']}'),
      androidParameters: AndroidParameters(
        packageName: "com.diatus.ecom",
        minimumVersion: 0,
      ),

      // dynamicLinkParametersOptions: DynamicLinkParametersOptions(
      //   shortDynamicLinkPathLength: ShortDynamicLinkPathLength.short,
      // ),
      iosParameters: IOSParameters(
        bundleId: 'com.google.FirebaseCppDynamicLinksTestApp.dev',
        minimumVersion: '0',
      ),
      socialMetaTagParameters: SocialMetaTagParameters(
        title: widget.snapshot['name'],
        imageUrl: Uri.parse(widget.snapshot['image']),
        description: 'Check out this amazing product',
      ),
    );

    Uri url;
    if (short) {
      final Uri shortLink = await parameters.link;
      url = shortLink;
    } else {
      url = (await parameters.longDynamicLink)!;
    }

    await FlutterShare.share(
      title: 'Checkout this product',
      text:
          '${widget.snapshot['name']}(Price for ${widget.snapshot['quantity']},Rs.${widget.snapshot['selling']}) and save upto ${widget.snapshot['mrp'] - widget.snapshot['selling']} OFF& get free home delivery',
      linkUrl: url.toString(),
      chooserTitle: 'Share to apps',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff6fb840),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          color: Colors.white,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.share_outlined,
              color: Colors.white,
            ),
            onPressed: () {
              _createDynamicLink(true);
            },
          ),
          StreamBuilder<QuerySnapshot>(
              stream: dataProvider.cart(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return snapshot.data!.docs.length > 0
                      ? GestureDetector(
                          child: Container(
                            height: 40,
                            width: 40,
                            padding: EdgeInsets.only(left: 4),
                            child: Stack(
                              children: [
                                Positioned(
                                    top: 16,
                                    child: Icon(Icons.shopping_cart_outlined,
                                        size: 25, color: Colors.white)),
                                Positioned(
                                    top: 8,
                                    right: 0,
                                    left: 2,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                              blurRadius: 6,
                                              color: Colors.grey.shade500)
                                        ],
                                      ),
                                      child: CircleAvatar(
                                          radius: 10,
                                          backgroundColor: Color(0xff32CC34),
                                          child: Text(
                                              '${snapshot.data!.docs.length}',
                                              style: GoogleFonts.poppins(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.bold))),
                                    )),
                              ],
                            ),
                          ),
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (BuildContext context) => Cart()));
                          },
                        )
                      : IconButton(
                          icon: Icon(Icons.shopping_cart_outlined,
                              size: 25, color: Colors.white),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (BuildContext context) => Cart()));
                          });
                }
                return IconButton(
                    icon: Icon(Icons.shopping_cart_outlined,
                        size: 25, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (BuildContext context) => Cart()));
                    });
              }),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(height: 30),
          CachedNetworkImage(
              imageUrl: widget.snapshot['image'],
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.width * 0.7),
          SizedBox(height: 20),
          ListTile(
            title: Text(
              '${widget.snapshot['name']}',
              style: GoogleFonts.poppins(
                  fontSize: 25, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Price for ${widget.snapshot['quantity']}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: EdgeInsets.all(4),
                        alignment: Alignment.center,
                        child: Text(
                            widget.snapshot['category'].map((e) => e).first ??
                                '',
                            style: GoogleFonts.poppins(color: Colors.blue)),
                        decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4)),
                      ),
                    )),
                Expanded(
                    flex: 3,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 0, top: 8, bottom: 8),
                      child: widget.snapshot['tags'] != null &&
                              widget.snapshot['tags'].isNotEmpty
                          ? Container(
                              padding: EdgeInsets.all(4),
                              alignment: Alignment.center,
                              child: Text(
                                  widget.snapshot['tags'].map((e) => e).first ??
                                      '',
                                  style:
                                      GoogleFonts.poppins(color: Colors.amber)),
                              decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4)),
                            )
                          : Container(),
                    )),
                Expanded(flex: 4, child: Container()),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text(
                          'Rs.₹${widget.snapshot['selling']}',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        )),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          'M.R.P ₹${widget.snapshot['mrp']}',
                          style: GoogleFonts.poppins(
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Container(
                          padding: EdgeInsets.all(4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.green.withOpacity(0.3)),
                          child: Text(
                            'You Save ₹${widget.snapshot['mrp'] - widget.snapshot['selling']}',
                            style: GoogleFonts.poppins(
                                color: Colors.green,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                Text('(including all taxes)', style: GoogleFonts.poppins())
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: StreamBuilder<DocumentSnapshot>(
          stream: dataProvider.cartCheck(widget.snapshot.id),
          builder: (context, snapshotData) {
            if (snapshotData.hasData) {
              return snapshotData.data != null
                  ? Container(
                      height: 60,
                      child: ElevatedButton(
                        child: Text('Go to cart',
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (BuildContext context) => Cart()));
                        },
                      ),
                    )
                  : Container(
                      height: 60,
                      child: ElevatedButton(
                        child: Text('Add to cart',
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          CollectionReference reference = FirebaseFirestore
                              .instance
                              .collection('Users')
                              .doc(UserProvider.user!.uid)
                              .collection('Cart');
                          try {
                            await reference.doc(widget.snapshot.id).set(
                              {
                                "image": widget.snapshot['image'],
                                'name': widget.snapshot['name'],
                                'mrp': widget.snapshot['mrp'],
                                'wholesale': widget.snapshot['wholesale'],
                                'price': widget.snapshot['selling'],
                                'quantity': widget.snapshot['quantity'],
                                'count': 1,
                                'total': widget.snapshot['selling'],
                                'seller': widget.snapshot['seller'],
                                'sellerTotal': widget.snapshot['wholesale'],
                                'product': widget.snapshot.id
                              },
                            );
                          } catch (e) {}
                        },
                      ),
                    );
            }
            return Container(
              height: 60,
              child: ElevatedButton(
                child: Text('Add to cart',
                    style:
                        GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {},
              ),
            );
          }),
    );
  }
}
