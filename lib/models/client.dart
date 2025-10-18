import 'address.dart';

/// Model for client response from the API
class Client {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;
  final bool disabled;
  final int createdAt;
  final int lastSignInAt;
  final Map<String, dynamic>? customClaims;
  final String? status;
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? nationality;
  final String? phoneNumber;
  final Address? address;

  Client({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.emailVerified,
    required this.disabled,
    required this.createdAt,
    required this.lastSignInAt,
    this.customClaims,
    this.status,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.nationality,
    this.phoneNumber,
    this.address,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      emailVerified: json['emailVerified'] as bool,
      disabled: json['disabled'] as bool,
      createdAt: json['createdAt'] as int,
      lastSignInAt: json['lastSignInAt'] as int,
      customClaims: json['customClaims'] as Map<String, dynamic>?,
      status: json['status'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      nationality: json['nationality'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      address: json['address'] != null
          ? Address.fromJson(json['address'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'emailVerified': emailVerified,
      'disabled': disabled,
      'createdAt': createdAt,
      'lastSignInAt': lastSignInAt,
      'customClaims': customClaims,
      'status': status,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth,
      'nationality': nationality,
      'phoneNumber': phoneNumber,
      'address': address?.toJson(),
    };
  }
}

/// Model for updating user profile
class UpdateProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? nationality;
  final String? phoneNumber;
  final Address? address;

  UpdateProfileRequest({
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.nationality,
    this.phoneNumber,
    this.address,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (firstName != null) json['firstName'] = firstName;
    if (lastName != null) json['lastName'] = lastName;
    if (dateOfBirth != null) json['dateOfBirth'] = dateOfBirth;
    if (nationality != null) json['nationality'] = nationality;
    if (phoneNumber != null) json['phoneNumber'] = phoneNumber;
    if (address != null) json['address'] = address!.toJson();

    return json;
  }
}
