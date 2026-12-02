class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    this.phone,
    this.website,
  });

  final int id;
  final String name;
  final String email;
  final Address address;
  final String? phone;
  final String? website;

  String get city => address.city;

  // "1-770-736-8031 x56442" → "17707368031": digits before the extension, for tel:
  String? get phoneDigits =>
      phone?.split(' x').first.replaceAll(RegExp(r'\D'), '');

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    email: json['email'] as String,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    phone: json['phone'] as String?,
    website: json['website'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'address': address.toJson(),
    'phone': phone,
    'website': website,
  };
}

class Address {
  const Address({required this.city, required this.geo});

  final String city;
  final Geo geo;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    city: json['city'] as String,
    geo: Geo.fromJson(json['geo'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {'city': city, 'geo': geo.toJson()};
}

class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  // The API sends coordinates as strings: "lat": "-37.3159".
  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
    lat: double.parse(json['lat'] as String),
    lng: double.parse(json['lng'] as String),
  );

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};
}
