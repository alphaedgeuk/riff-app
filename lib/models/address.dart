/// Model for UK address from Ideal Postcodes API
class UKAddress {
  final String line1;
  final String line2;
  final String line3;
  final String postTown;
  final String county;
  final String postcode;

  UKAddress({
    required this.line1,
    required this.line2,
    required this.line3,
    required this.postTown,
    required this.county,
    required this.postcode,
  });

  factory UKAddress.fromJson(Map<String, dynamic> json) {
    return UKAddress(
      line1: json['line_1'] ?? '',
      line2: json['line_2'] ?? '',
      line3: json['line_3'] ?? '',
      postTown: json['post_town'] ?? '',
      county: json['county'] ?? '',
      postcode: json['postcode'] ?? '',
    );
  }

  /// Returns a single-line formatted address for display in dropdown
  String get singleLineAddress {
    final parts = [
      if (line1.isNotEmpty) line1,
      if (line2.isNotEmpty) line2,
      if (line3.isNotEmpty) line3,
      if (postTown.isNotEmpty) postTown,
    ];
    return parts.join(', ');
  }

  /// Returns the primary address line (typically street address with house number)
  String get primaryAddressLine {
    return line1;
  }

  /// Returns the city/town
  String get city {
    return postTown;
  }
}

/// Model for Address used in API requests/responses (matches API spec)
class Address {
  final String? postcode;
  final String? addressLine1;
  final String? addressLine2;
  final String? cityOrTown;

  Address({
    this.postcode,
    this.addressLine1,
    this.addressLine2,
    this.cityOrTown,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      postcode: json['postcode'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      cityOrTown: json['cityOrTown'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (postcode != null) json['postcode'] = postcode;
    if (addressLine1 != null) json['addressLine1'] = addressLine1;
    if (addressLine2 != null) json['addressLine2'] = addressLine2;
    if (cityOrTown != null) json['cityOrTown'] = cityOrTown;

    return json;
  }
}
