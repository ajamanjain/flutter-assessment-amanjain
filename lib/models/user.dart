class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
    required this.company,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final Address address;
  final Company company;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      website: json['website'] as String? ?? '',
      address: Address.fromJson(
        json['address'] as Map<String, dynamic>? ?? const {},
      ),
      company: Company.fromJson(
        json['company'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  /// First letters of the first and last name, e.g. "Leanne Graham" -> "LG".
  /// Titles such as "Mrs." are skipped.
  String get initials {
    final parts = name
        .split(' ')
        .where((part) => part.isNotEmpty && !part.endsWith('.'))
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'] as String? ?? '',
      suite: json['suite'] as String? ?? '',
      city: json['city'] as String? ?? '',
      zipcode: json['zipcode'] as String? ?? '',
    );
  }

  String get formatted =>
      [suite, street, city, zipcode].where((s) => s.isNotEmpty).join(', ');
}

class Company {
  const Company({required this.name, required this.catchPhrase});

  final String name;
  final String catchPhrase;

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      name: json['name'] as String? ?? '',
      catchPhrase: json['catchPhrase'] as String? ?? '',
    );
  }
}
