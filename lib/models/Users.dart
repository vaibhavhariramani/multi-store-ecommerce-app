import 'package:cloud_firestore/cloud_firestore.dart';

class Users {
  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final String? address;
  final String provider;
  final DateTime? createdAt;

  const Users({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.photoUrl,
    this.address,
    this.provider = 'password',
    this.createdAt,
  });

  Users copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? photoUrl,
    String? address,
  }) {
    return Users(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      address: address ?? this.address,
      provider: provider,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'address': address,
      'provider': provider,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory Users.fromJson(Map<String, dynamic> json, {required String id}) {
    final dynamic rawCreatedAt = json['createdAt'];
    return Users(
      id: id,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      photoUrl: json['photoUrl'] as String?,
      address: json['address'] as String?,
      provider: json['provider'] as String? ?? 'password',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
    );
  }
}
